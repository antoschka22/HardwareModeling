library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all; -- for uniform() (pseudo random data)

use work.fifo_pkg.all;

--------------------------------------------------------------------------------
-- FIFO testbench
--
-- STRUCTURE (overview):
--   1) clock generator         : free running clock, stops when sim_done = true
--   2) stimulus process        : ONLY drives the FIFO (via fifo_write/fifo_read/
--                                fifo_read_write/reset_fifo) - no checks here
--   3) monitor process         : contains a REFERENCE MODEL of the FIFO
--                                (software queue + fill counter). At every
--                                rising edge it samples what the UUT sees
--                                (wr, rd, wr_data, res_n), updates the model and
--                                shortly afterwards compares ALL UUT outputs
--                                (empty, full, half_full, rd_data) with the model.
--
--   Because the monitor checks every single clock cycle automatically, a new
--   test only needs new stimulus - no new assertions have to be written.
--
-- TIMING CONVENTION:
--   Inputs are changed IN_DELAY (1 ns) after a rising edge, the monitor
--   checks outputs CHECK_DELAY (CLK_PERIOD/4) after a rising edge.
--   => outputs are stable when we look at them, no delta-cycle problems.
--
-- FIFO behaviour (from lib/mem/doc.md, fifo_1c1r1w):
--   * write: wr='1' at a rising edge stores wr_data
--   * read : rd='1' at a rising edge -> rd_data shows the word right AFTER
--            that edge and HOLDS it until the next read (NOT fall-through!)
--   * empty     = '1' <=> 0 words stored
--   * full      = '1' <=> DEPTH words stored
--   * half_full = '1' <=> at least DEPTH/2 words stored
--   * flags are registered, i.e. valid right after the edge of the operation
--------------------------------------------------------------------------------

entity fifo_tb is
	generic (
		DEPTH      : positive := 4;
		DATA_WIDTH : positive := 8
	);
end entity;

architecture tb of fifo_tb is
	constant CLK_PERIOD  : time := 10 ns;
	constant IN_DELAY    : time := 1 ns;            -- inputs change this long after the edge
	constant CHECK_DELAY : time := CLK_PERIOD / 4;  -- outputs are checked this long after the edge

	signal sim_done : boolean := false;

	signal clk   : std_ulogic := '0';
	signal res_n : std_ulogic := '1';

	signal rd_data : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	signal rd      : std_ulogic := '0';

	signal wr_data : std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
	signal wr      : std_ulogic := '0';

	signal empty     : std_ulogic;
	signal full      : std_ulogic;
	signal half_full : std_ulogic;
begin

	----------------------------------------------------------------------------
	-- 1) Clock generation: toggles every half period until sim_done is set.
	--    (stopping the clock lets the simulator finish on its own)
	----------------------------------------------------------------------------
	clk <= not clk after CLK_PERIOD / 2 when not sim_done else '0';


	----------------------------------------------------------------------------
	-- 2) Stimulus
	----------------------------------------------------------------------------
	stimulus : process
		-- seeds for the pseudo random generator (fixed -> reproducible runs)
		variable seed1 : positive := 42;
		variable seed2 : positive := 1337;

		-- number of words the stimulus *thinks* are in the FIFO.
		-- Used only to decide what we are allowed to do (never read when
		-- empty, never write when full) - checking is done by the monitor.
		-- IMPORTANT: integer (not natural)! With a faulty FIFO, writes may be
		-- skipped, and a natural going below 0 would crash the simulation
		-- (fatal error) before any error is reported -> fault not detected.
		variable level : integer := 0;

		variable dummy : std_ulogic_vector(DATA_WIDTH-1 downto 0);

		-- returns a random data word (random data finds address/aliasing bugs,
		-- e.g. a FIFO that only uses half of its memory)
		impure function rand_data return std_ulogic_vector is
			variable r : real;
			variable v : std_ulogic_vector(DATA_WIDTH-1 downto 0);
		begin
			for i in v'range loop
				uniform(seed1, seed2, r);
				v(i) := '1' when r > 0.5 else '0';
			end loop;
			return v;
		end function;

		-- wait until IN_DELAY after the next rising edge
		procedure next_cycle is
		begin
			wait until rising_edge(clk);
			wait for IN_DELAY;
		end procedure;

		-- wait n clock cycles without doing anything (idle cycles)
		procedure idle(n : natural) is
		begin
			for i in 1 to n loop
				next_cycle;
			end loop;
		end procedure;

		-- Write one word. The guard prevents us from violating the interface
		-- if a faulty FIFO reports "full" too early (otherwise the UUT's own
		-- severity failure assertion would abort the simulation).
		procedure fifo_write(data: in std_ulogic_vector(DATA_WIDTH-1 downto 0)) is
		begin
			-- our own bookkeeping says the FIFO is full -> never write
			-- (only happens if earlier accesses were skipped due to a faulty UUT)
			if level >= DEPTH then
				next_cycle;
				return;
			end if;
			if full = '1' then
				report "fifo_write: FIFO reports full although " & integer'image(level) &
				       " of " & integer'image(DEPTH) & " words are stored" severity error;
				next_cycle;          -- skip this write, but still consume one cycle
				return;
			end if;
			wr_data <= data;
			wr      <= '1';
			next_cycle;              -- the UUT samples wr/wr_data at this edge
			wr      <= '0';
			level   := level + 1;
		end procedure;

		-- Read one word. rd_data is valid right after the edge where rd = '1'
		-- was sampled (we are IN_DELAY after that edge here).
		procedure fifo_read(data: out std_ulogic_vector(DATA_WIDTH-1 downto 0)) is
		begin
			-- our own bookkeeping says the FIFO is empty -> never read
			-- (only happens if earlier accesses were skipped due to a faulty UUT)
			if level <= 0 then
				data := (others => 'X');
				next_cycle;
				return;
			end if;
			if empty = '1' then
				report "fifo_read: FIFO reports empty although " & integer'image(level) &
				       " words are stored" severity error;
				data := (others => 'X');
				next_cycle;
				return;
			end if;
			rd    <= '1';
			next_cycle;              -- the UUT samples rd at this edge
			rd    <= '0';
			data  := rd_data;        -- word that was read
			level := level - 1;
		end procedure;

		-- Read and write in the SAME cycle (cannot be done with the two
		-- blocking procedures above). Only allowed if 0 < level < DEPTH.
		procedure fifo_read_write(wdata : in  std_ulogic_vector(DATA_WIDTH-1 downto 0);
		                          rdata : out std_ulogic_vector(DATA_WIDTH-1 downto 0)) is
		begin
			-- only legal if 0 < level < DEPTH (by our own bookkeeping)
			if level <= 0 or level >= DEPTH then
				rdata := (others => 'X');
				next_cycle;
				return;
			end if;
			if empty = '1' or full = '1' then
				report "fifo_read_write: unexpected flags (empty=" & to_string(empty) &
				       ", full=" & to_string(full) & ") at level " & integer'image(level)
				       severity error;
				next_cycle;
				return;
			end if;
			wr_data <= wdata;
			wr      <= '1';
			rd      <= '1';
			next_cycle;
			wr      <= '0';
			rd      <= '0';
			rdata   := rd_data;
			-- level stays the same (one in, one out)
		end procedure;

		-- asynchronous reset for 2 cycles
		procedure reset_fifo is
		begin
			wr    <= '0';
			rd    <= '0';
			res_n <= '0';
			idle(2);
			res_n <= '1';
			level := 0;
			idle(1);
		end procedure;

		-- convenience: write n random words / read n words
		procedure write_n(n : natural) is
		begin
			for i in 1 to n loop
				fifo_write(rand_data);
			end loop;
		end procedure;

		procedure read_n(n : natural) is
			variable d : std_ulogic_vector(DATA_WIDTH-1 downto 0);
		begin
			for i in 1 to n loop
				fifo_read(d);
			end loop;
		end procedure;

	begin
		-- the very first thing: reset the UUT (res_n starts at '1'!)
		wait for IN_DELAY;
		reset_fifo;

		-- ===== Test 1: single write / single read ==========================
		-- empty must go 1->0->1, data must come back correctly.
		report "Test 1: single write/read";
		fifo_write(rand_data);
		idle(2);
		fifo_read(dummy);
		idle(2);

		-- ===== Test 2: fill completely, then drain completely ==============
		-- Monitor checks half_full exactly at DEPTH/2, full exactly at DEPTH,
		-- and the deassertion of the flags on the way back.
		report "Test 2: fill / drain";
		write_n(DEPTH);
		idle(3);                       -- full must stay set while idle
		read_n(DEPTH);
		idle(3);                       -- empty must stay set while idle

		-- ===== Test 3: wraparound from every pointer position ==============
		-- Shift the pointers by one position each round, then fill & drain.
		-- Catches flag errors that only appear after the pointers wrapped
		-- (e.g. "full always set after wraparound") and memory aliasing.
		report "Test 3: wraparound at every offset";
		for offset in 0 to DEPTH-1 loop
			write_n(1);
			read_n(1);                 -- pointers advanced by one
			write_n(DEPTH);
			read_n(DEPTH);
		end loop;

		-- ===== Test 4: slow access with idle cycles in between =============
		-- rd_data must HOLD the last read value while no read happens.
		-- This detects a fall-through FIFO (rd_data changes without rd).
		report "Test 4: reads/writes with gaps (no fall-through)";
		for i in 1 to DEPTH loop
			fifo_write(rand_data);
			idle(2);
		end loop;
		for i in 1 to DEPTH loop
			fifo_read(dummy);
			idle(2);
		end loop;
		-- read the last element, then write new data into the empty FIFO:
		-- rd_data must still show the old word (fall-through would show new)
		fifo_write(rand_data);
		fifo_read(dummy);
		write_n(2);
		idle(3);
		read_n(2);

		-- ===== Test 5: simultaneous read and write at every fill level =====
		-- Level must stay constant -> flags must not change, data order kept.
		-- Interesting: level 1 (empty must NOT be set), level DEPTH-1 (full
		-- must NOT be set), levels DEPTH/2-1 and DEPTH/2 (half_full border).
		report "Test 5: simultaneous read/write";
		for lvl in 1 to DEPTH-1 loop
			write_n(1);                -- now level = lvl
			for i in 1 to DEPTH + 1 loop   -- > DEPTH -> pointers wrap around
				fifo_read_write(rand_data, dummy);
			end loop;
		end loop;
		read_n(DEPTH-1);
		idle(2);

		-- ===== Test 6: alternating write/read back-to-back ==================
		report "Test 6: back-to-back alternating";
		for i in 1 to 2*DEPTH loop
			fifo_write(rand_data);
			fifo_read(dummy);
		end loop;

		-- ===== Test 7: reset while the FIFO is full ========================
		-- After reset: empty=1, full=0, half_full=0, old data gone.
		report "Test 7: reset when full";
		write_n(DEPTH);
		reset_fifo;
		idle(2);
		write_n(DEPTH);                -- FIFO must work normally again
		read_n(DEPTH);

		-- ===== Test 8: reset while half full ===============================
		report "Test 8: reset when half full";
		write_n(DEPTH/2);
		reset_fifo;
		write_n(1);
		read_n(1);

		-- ===== Test 9: special data patterns (all 0 / all 1 / alternating) =
		-- detects stuck-at bits in the data path.
		report "Test 9: data patterns";
		for i in 1 to DEPTH loop
			if i mod 2 = 0 then
				fifo_write((others => '0'));
			else
				fifo_write((others => '1'));
			end if;
		end loop;
		read_n(DEPTH);

		-- ADD NEW TESTS HERE (just call the procedures, the monitor checks).

		idle(5);
		report "Testbench done";
		sim_done <= true;
		wait;
	end process;


	----------------------------------------------------------------------------
	-- 3) Monitor + reference model: checks every UUT output in every cycle
	----------------------------------------------------------------------------
	monitor : process
		-- the reference model: a circular buffer + number of stored words
		type mem_t is array(0 to DEPTH-1) of std_ulogic_vector(DATA_WIDTH-1 downto 0);
		variable model      : mem_t;
		variable head, tail : natural range 0 to DEPTH-1 := 0;  -- read / write position
		variable count      : natural range 0 to DEPTH   := 0;  -- words stored

		-- what the UUT saw at the rising edge
		variable s_wr, s_rd   : std_ulogic;
		variable s_wr_data    : std_ulogic_vector(DATA_WIDTH-1 downto 0);
		variable s_res_n      : std_ulogic;

		variable expected     : std_ulogic_vector(DATA_WIDTH-1 downto 0);
		variable last_read    : std_ulogic_vector(DATA_WIDTH-1 downto 0);
		variable last_valid   : boolean := false;   -- has something been read since reset?
		variable did_read     : boolean;

		variable exp_empty, exp_full, exp_half : std_ulogic;
	begin
		-- do not check anything before the first reset (outputs are 'U')
		wait until res_n = '0';

		loop
			wait until rising_edge(clk);
			-- sample the inputs exactly as the UUT sees them at this edge
			s_wr      := wr;
			s_rd      := rd;
			s_wr_data := wr_data;
			s_res_n   := res_n;

			wait for CHECK_DELAY;    -- let the UUT outputs settle

			did_read := false;
			if s_res_n = '0' or res_n = '0' then
				-- reset (asynchronous -> also check the current value of res_n)
				head := 0; tail := 0; count := 0;
				last_valid := false;
			else
				-- read first (simultaneous r/w only happens if count > 0)
				if s_rd = '1' then
					if count = 0 then
						report "MONITOR: testbench read from empty FIFO" severity error;
					else
						expected := model(head);
						head     := (head + 1) mod DEPTH;
						count    := count - 1;
						did_read := true;
					end if;
				end if;
				if s_wr = '1' then
					if count = DEPTH then
						report "MONITOR: testbench wrote to full FIFO" severity error;
					else
						model(tail) := s_wr_data;
						tail        := (tail + 1) mod DEPTH;
						count       := count + 1;
					end if;
				end if;
			end if;

			-- expected flags from the model
			exp_empty := '1' when count = 0           else '0';
			exp_full  := '1' when count = DEPTH       else '0';
			exp_half  := '1' when count >= DEPTH / 2  else '0';

			assert empty = exp_empty
				report "empty flag wrong: is " & to_string(empty) & ", expected " &
				       to_string(exp_empty) & " (words stored: " & integer'image(count) & ")"
				severity error;
			assert full = exp_full
				report "full flag wrong: is " & to_string(full) & ", expected " &
				       to_string(exp_full) & " (words stored: " & integer'image(count) & ")"
				severity error;
			assert half_full = exp_half
				report "half_full flag wrong: is " & to_string(half_full) & ", expected " &
				       to_string(exp_half) & " (words stored: " & integer'image(count) & ")"
				severity error;

			-- data checks
			if did_read then
				-- the word read in this cycle must be the oldest word (FIFO order)
				assert rd_data = expected
					report "read data wrong: is " & to_string(rd_data) &
					       ", expected " & to_string(expected)
					severity error;
				last_read  := expected;
				last_valid := true;
			elsif last_valid then
				-- no read -> rd_data must keep the last read word
				assert rd_data = last_read
					report "rd_data changed without a read (fall-through?): is " &
					       to_string(rd_data) & ", expected " & to_string(last_read)
					severity error;
			end if;
		end loop;
	end process;


	-- Do not change this instance (neither its name nor the component instantiation)
	uut : fifo
	generic map (
		DEPTH      => DEPTH,
		DATA_WIDTH => DATA_WIDTH
	)
	port map (
		clk       => clk,
		res_n     => res_n,
		rd_data   => rd_data,
		rd        => rd,
		wr_data   => wr_data,
		wr        => wr,
		empty     => empty,
		full      => full,
		half_full => half_full
	);
end architecture;

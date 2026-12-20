library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;   -- file I/O: text, line, readline, read, write, writeline

-- Testbench: entity has no ports.
-- Flow: 1) write all lines of debugdata_in.txt into the RAM
--       2) read all 256 addresses, dump the valid ones to debugdata_out.txt
--       3) self-checking asserts for the bypass and the zero register
-- "make check_vsim" diffs debugdata_out.txt against the sorted input file
-- (plus "0: 00000000"), so the OUTPUT FORMAT must match exactly: "ADDR: BITS".
-- (GHDL is broken on this machine (missing libgnarl), so use check_vsim.)
entity simple_dp_ram_tb is
end entity;

architecture tb of simple_dp_ram_tb is

	-- the task requires 8/8 here; the check compares 8-bit data
	constant ADDR_WIDTH : positive := 8;
	constant DATA_WIDTH : positive := 8;
	constant CLK_PERIOD : time := 20 ns;   -- 50 MHz, same as the board
	-- false for submission: only write what is in debugdata_in.txt
	constant EXTRA_TESTS : boolean := false;

	signal clk   : std_ulogic := '0';
	signal res_n : std_ulogic := '1';     -- not in reset (arch ignores it anyway)

	signal rd_addr : std_ulogic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
	signal rd_data : std_ulogic_vector(DATA_WIDTH - 1 downto 0);

	signal wr_en   : std_ulogic := '0';
	signal wr_addr : std_ulogic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
	signal wr_data : std_ulogic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');

	-- set to true at the end -> clock stops -> simulation ends by itself
	signal stop : boolean := false;

begin

	-- Unit Under Test. To test beh_reset instead, change "(arch)".
	uut : entity work.simple_dp_ram(arch)
	generic map (
		ADDR_WIDTH => ADDR_WIDTH,
		DATA_WIDTH => DATA_WIDTH
	)
	port map (
		clk     => clk,
		res_n   => res_n,
		rd_addr => rd_addr,
		rd_data => rd_data,
		wr_en   => wr_en,
		wr_addr => wr_addr,
		wr_data => wr_data
	);

	-- Clock generator: runs until stop = true, then waits forever.
	clkgen : process
	begin
		while not stop loop
			clk <= '0';
			wait for CLK_PERIOD / 2;
			clk <= '1';
			wait for CLK_PERIOD / 2;
		end loop;
		wait;
	end process;

	-- Stimulus. Rule used here: CHANGE inputs at the falling edge, and the DUT
	-- samples them at the following rising edge. This avoids races with the
	-- DUT's rising_edge logic and gives clean waveforms.
	stimulus : process
		-- files are opened relative to the simulation directory
		-- (the Makefile copies tb/debugdata_in.txt there: *_SIM_PRE_CMD)
		file f_in  : text open READ_MODE is "debugdata_in.txt";
		file f_out : text open WRITE_MODE is "debugdata_out.txt";
		variable l_in, l_out : line;
		variable addr  : integer;
		variable colon : character;
		variable data  : std_ulogic_vector(DATA_WIDTH - 1 downto 0);
		variable ok    : boolean;
	begin
		wait until falling_edge(clk);

		-- Write phase: one line of the input file per clock cycle.
		-- Line format: "109: 01100011"
		while not endfile(f_in) loop
			readline(f_in, l_in);          -- get the next line from the file
			read(l_in, addr, ok);          -- parse the decimal integer
			next when not ok;              -- skip empty / malformed lines
			read(l_in, colon);             -- consume ':'
			read(l_in, data, ok);          -- parse the bit string (skips leading space)
			assert ok report "Could not parse data for address " & integer'image(addr) severity error;

			-- integer -> unsigned -> std_ulogic_vector
			wr_addr <= std_ulogic_vector(to_unsigned(addr, ADDR_WIDTH));
			wr_data <= data;
			wr_en   <= '1';
			wait until falling_edge(clk);  -- the rising edge in between does the write
		end loop;
		wr_en <= '0';
		file_close(f_in);

		-- Read phase: apply address, wait for the clock edge, sample result.
		-- One rising edge is needed because the RAM read is synchronous
		-- (rd_addr is registered inside the DUT).
		for i in 0 to 2**ADDR_WIDTH - 1 loop
			rd_addr <= std_ulogic_vector(to_unsigned(i, ADDR_WIDTH));
			wait until falling_edge(clk);
			-- is_X: true if any bit is 'U','X','Z','W','-' -> never written
			-- (address 0 always gives 0, so it is always printed)
			if not is_X(rd_data) then
				write(l_out, i);                 -- "42"
				write(l_out, string'(": "));     -- ": "  (string' qualifier needed)
				write(l_out, rd_data);           -- "01100011"
				writeline(f_out, l_out);         -- flush line to the file
			end if;
		end loop;
		file_close(f_out);

		-- Extra self-checks (bypass + zero register). Disabled by default:
		-- they perform additional writes that are NOT in debugdata_in.txt, and
		-- the grader's reference RAM (sub_tb_ref_ram_check) flags those.
		-- Set EXTRA_TESTS to true for your own debugging / in the exam.
		if EXTRA_TESTS then

		-- Bypass test: read and write the same address in the same cycle.
		-- The bypass is combinational, so rd_data must show wr_data BEFORE the
		-- rising edge (checked 1 ns after setting the inputs).
		-- NOTE: the literal "10100101" assumes DATA_WIDTH = 8. If the width
		-- changes, use e.g. std_ulogic_vector(to_unsigned(165, DATA_WIDTH)).
		rd_addr <= std_ulogic_vector(to_unsigned(42, ADDR_WIDTH));
		wr_addr <= std_ulogic_vector(to_unsigned(42, ADDR_WIDTH));
		wr_data <= "10100101";
		wr_en   <= '1';
		wait for 1 ns; -- before the next rising edge
		assert rd_data = "10100101" report "Write-through bypass failed" severity error;
		wait until falling_edge(clk);
		wr_en <= '0';
		wait until falling_edge(clk);
		-- bypass is off now -> value must really have been stored in the RAM
		assert rd_data = "10100101" report "Bypassed data was not written" severity error;

		-- Zero register test: address 0 must always read as 0
		rd_addr <= (others => '0');
		wr_addr <= (others => '0');
		wr_data <= (others => '1');
		wr_en   <= '1';
		wait until falling_edge(clk);
		wr_en <= '0';
		wait until falling_edge(clk);
		assert unsigned(rd_data) = 0 report "Address 0 did not read as 0" severity error;

		end if; -- EXTRA_TESTS

		-- Template for new checks in the exam:
		--   <drive inputs>; wait until falling_edge(clk);
		--   assert rd_data = <expected> report "<what failed>" severity error;

		report "Testbench done";
		stop <= true;   -- stops clkgen -> no more events -> simulation ends
		wait;           -- suspend this process forever
	end process;

end architecture;

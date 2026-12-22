library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.sync_pkg.all;

entity stopwatch is
	generic (
		CLK_PERIOD : time;
		DIGITS     : positive
	);
	port (
		clk     : in std_ulogic;
		res_n   : in std_ulogic;
		start_n : in std_ulogic;
		stop_n  : in std_ulogic;
		seconds : out unsigned(4*DIGITS-1 downto 0)
	);
end entity;

-- Block diagram:
--
--   start_n --> [sync x2] --start_n_sync--+--> [FF start_n_prev]
--                                         |          |
--   stop_n  --> [sync x2] --stop_n_sync---+--> [FF stop_n_prev]
--                                         v          v
--                               edge detection (1 -> 0 = press)
--                                         |
--                                         v
--                 +---------------- next-state logic ----------------+
--                 |  state (CLEARED/RUNNING/PAUSED), cnt, sec         |
--                 +---------------------------------------------------+
--                                         |
--                                       seconds
--
-- TIMING (see task.md):
--   * start_n is '0' at edge k -> start_n_sync is '0' after edge k+2
--     -> press detected at edge k+3 (sync = '0', prev = '1').
--   * A press takes effect at the edge where it is detected.
--   * cnt advances at every edge where the stopwatch was RUNNING BEFORE the
--     edge (i.e. state register = RUNNING) and sec has not saturated.
--     -> first advance one edge after the start, last advance AT the stop.
--   * Every CNT_MAX-th advance increments sec and cnt starts over at 0.
architecture arch of stopwatch is
	-- two synchronizer stages, as required by the task
	constant SYNC_STAGES : positive := 2;

	-- number of clock cycles per second (1 sec is a multiple of CLK_PERIOD)
	constant CNT_MAX : positive := 1 sec / CLK_PERIOD;

	-- highest displayable value with DIGITS hex digits: 16**DIGITS - 1
	constant SECONDS_MAX : unsigned(seconds'range) := (others => '1');

	type state_t is (CLEARED, RUNNING, PAUSED);

	-- synchronized buttons and their values at the previous edge
	signal start_n_sync, stop_n_sync : std_ulogic;
	signal start_n_prev, stop_n_prev : std_ulogic;

	-- registers and their next values (two-process pattern)
	signal state, state_next : state_t;
	signal cnt, cnt_next     : natural range 0 to CNT_MAX - 1;
	signal sec, sec_next     : unsigned(seconds'range);
begin

	-- Synchronizers. Reset value '1' = button released, so leaving the reset
	-- never looks like a 1 -> 0 transition (= a press).
	start_sync : sync
		generic map (
			SYNC_STAGES => SYNC_STAGES,
			RESET_VALUE => '1'
		)
		port map (
			clk      => clk,
			res_n    => res_n,
			data_in  => start_n,
			data_out => start_n_sync
		);

	stop_sync : sync
		generic map (
			SYNC_STAGES => SYNC_STAGES,
			RESET_VALUE => '1'
		)
		port map (
			clk      => clk,
			res_n    => res_n,
			data_in  => stop_n,
			data_out => stop_n_sync
		);

	-- All flip-flops (asynchronous active-low reset).
	sync_proc : process(clk, res_n)
	begin
		if res_n = '0' then
			start_n_prev <= '1';
			stop_n_prev  <= '1';
			state        <= CLEARED;
			cnt          <= 0;
			sec          <= (others => '0');
		elsif rising_edge(clk) then
			start_n_prev <= start_n_sync;
			stop_n_prev  <= stop_n_sync;
			state        <= state_next;
			cnt          <= cnt_next;
			sec          <= sec_next;
		end if;
	end process;

	-- Next-state logic. Default assignments first, so every signal is
	-- assigned in every path (no latches).
	comb_proc : process(all)
		variable start_pressed : boolean;
		variable stop_pressed  : boolean;
	begin
		state_next <= state;
		cnt_next   <= cnt;
		sec_next   <= sec;

		-- edge detection: '1' at the previous edge, '0' now
		start_pressed := start_n_sync = '0' and start_n_prev = '1';
		-- a stop press at the same edge as a start press is ignored
		stop_pressed  := stop_n_sync = '0' and stop_n_prev = '1' and not start_pressed;

		-- counter: advances if the stopwatch was running BEFORE this edge
		-- and seconds has not reached its maximum (no overflow)
		if state = RUNNING and sec /= SECONDS_MAX then
			if cnt = CNT_MAX - 1 then
				cnt_next <= 0;
				sec_next <= sec + 1;
			else
				cnt_next <= cnt + 1;
			end if;
		end if;

		-- state transitions (take effect at the edge of the detection)
		case state is
			when CLEARED =>
				if start_pressed then
					state_next <= RUNNING;
				end if;

			when RUNNING =>
				if stop_pressed then
					state_next <= PAUSED;
				end if;

			when PAUSED =>
				if start_pressed then
					state_next <= RUNNING;
				elsif stop_pressed then
					-- clear: also drop the time counted within the current second
					state_next <= CLEARED;
					cnt_next   <= 0;
					sec_next   <= (others => '0');
				end if;
		end case;
	end process;

	seconds <= sec;

end architecture;

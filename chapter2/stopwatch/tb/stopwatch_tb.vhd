library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity stopwatch_tb is
end entity;

-- Self-checking, cycle-accurate testbench for the stopwatch.
--
-- METHOD:
--   * Inputs are changed and outputs sampled at FALLING clock edges, so there
--     is never a race with the rising edges at which the design samples.
--   * The variable "cycle" counts the rising edges. After tick(1), "cycle" is
--     the number of the rising edge that just happened, and seconds shows the
--     value the design took at that edge.
--   * A button set to '0' now is first seen at rising edge cycle + 1 and the
--     press is detected DETECT_DELAY edges later (2 sync stages + 1 edge
--     detection register). All expected cycles are computed from N
--     (= 1 sec / CLK_PERIOD) and DETECT_DELAY, nothing is hard-coded.
--   * Every tick in an expect_* procedure checks seconds, so the whole
--     simulation (except during the reset) is checked cycle by cycle.
architecture tb of stopwatch_tb is
	constant CLK_PERIOD : time := 1 ms; -- Change as required
	constant DIGITS : integer := 2; -- Change as required

	component stopwatch is
		generic (
			CLK_PERIOD : time;
			DIGITS : integer
		);
		port (
			clk     : in std_ulogic;
			res_n   : in std_ulogic;
			start_n : in std_ulogic;
			stop_n  : in std_ulogic;
			seconds : out unsigned(4*DIGITS-1 downto 0)
		);
	end component;

	signal clk     : std_ulogic := '0';
	signal res_n   : std_ulogic := '0';
	signal start_n : std_ulogic := '1';
	signal stop_n  : std_ulogic := '1';
	signal seconds : unsigned(4*DIGITS-1 downto 0);

	signal stop_clk : boolean := false;

begin

	-- Clock generation: runs until the stimulus sets stop_clk.
	clkgen : process
	begin
		while not stop_clk loop
			clk <= '0'; wait for 0.5 * CLK_PERIOD;
			clk <= '1'; wait for 0.5 * CLK_PERIOD;
		end loop;
		wait;
	end process;

	stimulus : process
		constant N            : positive := 1 sec / CLK_PERIOD; -- cycles per second
		constant SYNC_STAGES  : positive := 2;
		constant DETECT_DELAY : positive := SYNC_STAGES + 1;
		constant MAX_SECONDS  : natural  := 2**(4*DIGITS) - 1;

		variable cycle     : natural := 0; -- number of the last rising edge
		variable start_rel : natural := 0; -- cycle after which start_n is released
		variable stop_rel  : natural := 0; -- cycle after which stop_n is released

		variable det     : natural; -- detection cycle of a press
		variable last    : natural; -- cycle of the last increment
		variable partial : natural; -- counter advances within the current second
		variable errors  : natural := 0;

		-- ---------------------------------------------------------------------
		-- basic helpers
		-- ---------------------------------------------------------------------

		-- Advance to the falling edge after the next n rising edges.
		-- Releases the buttons when their hold time is over.
		procedure tick(n : natural := 1) is
		begin
			for i in 1 to n loop
				wait until falling_edge(clk);
				cycle := cycle + 1;
				if cycle = start_rel then
					start_n <= '1';
				end if;
				if cycle = stop_rel then
					stop_n <= '1';
				end if;
			end loop;
		end procedure;

		procedure check(expected : natural; msg : string) is
		begin
			if seconds /= expected then
				errors := errors + 1;
			end if;
			assert seconds = expected
				report "cycle " & integer'image(cycle) & ": seconds = "
					& integer'image(to_integer(seconds)) & ", expected "
					& integer'image(expected) & " (" & msg & ")"
				severity error;
		end procedure;

		-- scenario sanity check: the expected cycle must still be in the future
		procedure check_future(c : natural; msg : string) is
		begin
			assert c > cycle
				report "TESTBENCH BUG: cycle " & integer'image(c) & " already passed ("
					& msg & ", now " & integer'image(cycle) & ")"
				severity failure;
		end procedure;

		-- ---------------------------------------------------------------------
		-- transactions: buttons and reset
		-- ---------------------------------------------------------------------

		-- Press start_n for "hold" cycles; det = cycle of the detected press.
		procedure press_start(hold : positive; det : out natural) is
		begin
			start_n   <= '0';
			start_rel := cycle + hold;
			det       := cycle + 1 + DETECT_DELAY;
		end procedure;

		procedure press_stop(hold : positive; det : out natural) is
		begin
			stop_n   <= '0';
			stop_rel := cycle + hold;
			det      := cycle + 1 + DETECT_DELAY;
		end procedure;

		-- both buttons at the same time (detected at the same edge)
		procedure press_both(hold : positive; det : out natural) is
		begin
			press_start(hold, det);
			press_stop(hold, det);
		end procedure;

		-- Asynchronous reset: seconds must be zero immediately, without an edge.
		procedure do_reset is
		begin
			start_n <= '1';
			stop_n  <= '1';
			res_n   <= '0';
			wait for CLK_PERIOD / 4; -- still in the low phase, no rising edge yet
			check(0, "asynchronous reset");
			tick(2);
			check(0, "during reset");
			res_n <= '1';
		end procedure;

		-- ---------------------------------------------------------------------
		-- transactions: expectations
		-- ---------------------------------------------------------------------

		-- seconds keeps the value "val" up to and including rising edge c
		procedure expect_stable(val : natural; c : natural; msg : string := "stable") is
		begin
			while cycle < c loop
				tick;
				check(val, msg);
			end loop;
		end procedure;

		-- seconds is "val" until edge c-1 and becomes val+1 exactly at edge c
		procedure expect_inc(val : natural; c : natural) is
		begin
			check_future(c, "expect_inc");
			expect_stable(val, c - 1, "too early increment to " & integer'image(val + 1));
			tick;
			check(val + 1, "increment expected exactly here");
		end procedure;

		-- seconds is "val" until edge c-1 and becomes 0 exactly at edge c
		procedure expect_clear(val : natural; c : natural) is
		begin
			check_future(c, "expect_clear");
			expect_stable(val, c - 1, "too early clear");
			tick;
			check(0, "clear expected exactly here");
		end procedure;

		-- Wait (checking "val") so that a press issued next is detected at edge d.
		procedure goto_press(val : natural; d : natural) is
		begin
			check_future(d - DETECT_DELAY, "goto_press");
			expect_stable(val, d - 1 - DETECT_DELAY);
		end procedure;

	begin
		report "N = " & integer'image(N) & " cycles per second, max seconds = "
			& integer'image(MAX_SECONDS);

		-- =====================================================================
		report "T1: after reset the stopwatch is cleared and does not count";
		do_reset;
		expect_stable(0, cycle + 3*N, "cleared after reset must not count");

		-- =====================================================================
		report "T2: stop while cleared has no effect";
		press_stop(2, det);
		expect_stable(0, det + 2*N, "stop while cleared");

		-- =====================================================================
		report "T3: start from cleared (1-cycle press) counts from zero";
		press_start(1, det);
		expect_inc(0, det + N);
		expect_inc(1, det + 2*N);
		expect_inc(2, det + 3*N);
		last := det + 3*N; -- seconds = 3

		-- =====================================================================
		report "T4: start while running (held for 2.5 s) has no effect";
		press_start(5*N/2, det);
		expect_inc(3, last + N);
		expect_inc(4, last + 2*N);
		expect_inc(5, last + 3*N);
		last := last + 3*N; -- seconds = 6

		-- =====================================================================
		report "T5: pause within a second (stop held 2 s must not clear), resume";
		-- stop detected at 87 % of the second (like the 38.870 s example)
		goto_press(6, last + (N*87)/100);
		press_stop(2*N, det);
		partial := det - last; -- advances incl. the one at the stop edge
		expect_stable(6, det + 3*N, "paused");
		press_start(3, det);
		expect_inc(6, det + N - partial); -- only the rest of the second
		last := det + N - partial;
		expect_inc(7, last + N);
		last := last + N; -- seconds = 8

		-- =====================================================================
		report "T6: stop detected exactly at the increment edge";
		goto_press(8, last + N);
		press_stop(1, det);
		expect_inc(8, det);     -- the last advance still increments
		expect_stable(9, det + 2*N, "paused after increment");
		press_start(1, det);
		expect_inc(9, det + N); -- a full second remains
		last := det + N; -- seconds = 10

		-- =====================================================================
		report "T7: stop detected one edge before the increment edge";
		goto_press(10, last + N - 1);
		press_stop(1, det);
		expect_stable(10, det + 2*N, "paused one cycle before increment");
		press_start(1, det);
		expect_inc(10, det + 1); -- only one advance left
		last := det + 1; -- seconds = 11

		-- =====================================================================
		report "T8: start and stop at the same edge while running: stop ignored";
		goto_press(11, last + N/3);
		press_both(2, det);
		expect_inc(11, last + N);
		expect_inc(12, last + 2*N);
		last := last + 2*N; -- seconds = 13

		-- =====================================================================
		report "T9: start and stop at the same edge while paused: resume, no clear";
		goto_press(13, last + N/4);
		press_stop(1, det);
		partial := det - last;
		expect_stable(13, det + N, "paused");
		press_both(2, det);
		expect_inc(13, det + N - partial);
		last := det + N - partial; -- seconds = 14

		-- =====================================================================
		report "T10: clear from paused (also drops the partial second)";
		goto_press(14, last + N/2);
		press_stop(1, det);
		expect_stable(14, det + N, "paused before clear");
		press_stop(1, det);
		expect_clear(14, det);
		expect_stable(0, det + 2*N, "cleared must not count");
		-- stop while cleared again: still nothing
		press_stop(1, det);
		expect_stable(0, det + N, "stop while cleared");
		press_start(1, det);
		expect_inc(0, det + N); -- a FULL second after the start
		expect_inc(1, det + 2*N);
		last := det + 2*N; -- seconds = 2

		-- =====================================================================
		report "T11: start and stop at the same edge while cleared: start";
		goto_press(2, last + N/2);
		press_stop(1, det);
		expect_stable(2, det + N, "paused");
		press_stop(1, det);
		expect_clear(2, det);
		expect_stable(0, det + N, "cleared");
		press_both(1, det);
		expect_inc(0, det + N);
		last := det + N; -- seconds = 1

		-- =====================================================================
		report "T12: asynchronous reset while running (mid-second)";
		expect_stable(1, last + N/2);
		do_reset;
		expect_stable(0, cycle + 2*N, "cleared after reset must not count");
		press_start(1, det);
		expect_inc(0, det + N); -- partial second was cleared by the reset
		last := det + N;

		-- =====================================================================
		report "T13: count up to the maximum, no overflow";
		for i in 1 to MAX_SECONDS - 1 loop
			expect_inc(i, last + N);
			last := last + N;
		end loop;
		check(MAX_SECONDS, "maximum reached");
		expect_stable(MAX_SECONDS, cycle + 3*N, "saturated, must not overflow");
		-- pause, resume: stays at the maximum
		press_stop(1, det);
		expect_stable(MAX_SECONDS, det + N, "saturated + paused");
		press_start(1, det);
		expect_stable(MAX_SECONDS, det + 2*N, "saturated + resumed");
		-- pause and clear: back to zero, counting starts again normally
		press_stop(1, det);
		expect_stable(MAX_SECONDS, det + N, "saturated + paused");
		press_stop(1, det);
		expect_clear(MAX_SECONDS, det);
		expect_stable(0, det + N, "cleared after saturation");
		press_start(1, det);
		expect_inc(0, det + N);
		expect_inc(1, det + 2*N);

		-- =====================================================================
		if errors = 0 then
			report "Testbench finished after " & integer'image(cycle)
				& " cycles: all checks passed";
		else
			report "Testbench finished after " & integer'image(cycle)
				& " cycles: " & integer'image(errors) & " error(s)"
				severity error;
		end if;

		stop_clk <= true;
		wait;
	end process;

	-- Do not change this instantiation (the architecture is selected by a configuration)
	uut : stopwatch
		generic map (
			CLK_PERIOD => CLK_PERIOD,
			DIGITS     => DIGITS
		)
		port map (
			clk     => clk,
			res_n   => res_n,
			start_n => start_n,
			stop_n  => stop_n,
			seconds => seconds
		);

end architecture;

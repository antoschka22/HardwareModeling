library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ssd_pkg.all;

architecture top_arch of top is
	constant CLK_PERIOD : time := 20 ns; -- 50 MHz board clock
	constant DIGITS : integer := 4;

	component stopwatch is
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
	end component;

	signal seconds : unsigned(4*DIGITS-1 downto 0);

begin

	-- keys are active-low: keys(0) = reset, keys(1) = start, keys(2) = stop
	stopwatch_inst : stopwatch
		generic map (
			CLK_PERIOD => CLK_PERIOD,
			DIGITS     => DIGITS
		)
		port map (
			clk     => clk,
			res_n   => keys(0),
			start_n => keys(1),
			stop_n  => keys(2),
			seconds => seconds
		);

	-- seconds in binary on the red LEDs (the two upper LEDs stay off)
	ledr(17 downto 16) <= (others => '0');
	ledr(15 downto 0)  <= std_ulogic_vector(seconds);

	-- one hexadecimal digit per seven-segment display
	hex0 <= to_segs(std_ulogic_vector(seconds(3 downto 0)));
	hex1 <= to_segs(std_ulogic_vector(seconds(7 downto 4)));
	hex2 <= to_segs(std_ulogic_vector(seconds(11 downto 8)));
	hex3 <= to_segs(std_ulogic_vector(seconds(15 downto 12)));

	hex4 <= SSD_CHAR_OFF;
	hex5 <= SSD_CHAR_OFF;
	hex6 <= SSD_CHAR_OFF;
	hex7 <= SSD_CHAR_OFF;

end architecture;

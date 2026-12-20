library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.math_pkg.all;
use work.ssd_pkg.all;   -- to_segs(), SSD_CHAR_OFF for the 7-segment displays

-- Top level for the FPGA board (the entity "top" lives in lib/top).
-- Available I/O: clk, keys(3 downto 0) (ACTIVE-LOW: pressed = '0'),
-- switches(17 downto 0), hex0..hex7 (7-seg displays), plus LEDs and so on (see lib/top).
--
-- Board usage:
--   SW3..0  = read address   -> shown on HEX0
--   SW7..4  = write address  -> shown on HEX1
--   SW11..8 = write data     -> shown on HEX2
--   KEY3    = write (held down = wr_en '1' every clock cycle)
--   KEY0    = reset (only affects the beh_reset instance)
--   HEX3    = rd_data of RAM without reset
--   HEX4    = rd_data of RAM with reset
-- Free for exam extensions: switches(17 downto 12), keys(2..1), hex5..hex7.
architecture top_arch of top is
	signal rd_data       : std_ulogic_vector(3 downto 0);
	signal rd_data_reset : std_ulogic_vector(3 downto 0);
begin

	-- "entity work.X(arch)" = direct instantiation, choosing the architecture
	-- explicitly (needed here because the entity has two architectures).
	ram_inst : entity work.simple_dp_ram(arch)
	generic map (
		ADDR_WIDTH => 4,   -- 16 entries
		DATA_WIDTH => 4    -- 4 bits each = 1 hex digit
	)
	port map (
		clk     => clk,
		res_n   => keys(0),
		rd_addr => switches(3 downto 0),
		rd_data => rd_data,
		wr_en   => not keys(3),        -- keys are active-low -> invert
		wr_addr => switches(7 downto 4),
		wr_data => switches(11 downto 8)
	);

	ram_reset_inst : entity work.simple_dp_ram(beh_reset)
	generic map (
		ADDR_WIDTH => 4,
		DATA_WIDTH => 4
	)
	port map (
		clk     => clk,
		res_n   => keys(0),
		rd_addr => switches(3 downto 0),
		rd_data => rd_data_reset,
		wr_en   => not keys(3),
		wr_addr => switches(7 downto 4),
		wr_data => switches(11 downto 8)
	);

	-- to_segs takes a 4-bit value and returns the 7-seg pattern for 0..F
	hex0 <= to_segs(switches(3 downto 0));
	hex1 <= to_segs(switches(7 downto 4));
	hex2 <= to_segs(switches(11 downto 8));
	hex3 <= to_segs(rd_data);
	hex4 <= to_segs(rd_data_reset);
	hex5 <= SSD_CHAR_OFF;   -- unused displays switched off
	hex6 <= SSD_CHAR_OFF;
	hex7 <= SSD_CHAR_OFF;

end architecture;

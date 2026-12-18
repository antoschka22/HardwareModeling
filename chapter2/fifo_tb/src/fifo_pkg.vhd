library ieee;
use ieee.std_logic_1164.all;

package fifo_pkg is

	component fifo is
		generic (
			DEPTH      : positive;
			DATA_WIDTH : positive
		);
		port (
			clk       : in  std_ulogic;
			res_n     : in  std_ulogic;

			rd_data   : out std_ulogic_vector(DATA_WIDTH-1 downto 0);
			rd        : in  std_ulogic;
			empty     : out std_ulogic;

			half_full : out std_ulogic;

			wr_data   : in  std_ulogic_vector(DATA_WIDTH-1 downto 0);
			wr        : in  std_ulogic;
			full      : out std_ulogic
		);
	end component;

end package;

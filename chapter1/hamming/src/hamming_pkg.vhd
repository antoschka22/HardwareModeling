library ieee;
use ieee.std_logic_1164.all;

package hamming_pkg is

	component hamming_enc is
		port (
			data : in  std_ulogic_vector(3 downto 0);
			code : out std_ulogic_vector(1 to 7)
		);
	end component;

	component hamming_dec is
		port (
			code    : in  std_ulogic_vector(1 to 7);
			data    : out std_ulogic_vector(3 downto 0);
			err_pos : out std_ulogic_vector(2 downto 0)
		);
	end component;

end package;


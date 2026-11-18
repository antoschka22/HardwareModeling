library ieee;
use ieee.std_logic_1164.all;

package sn7485_pkg is

	component comp8 is
		port (
			A : in std_ulogic_vector(7 downto 0);
			B : in std_ulogic_vector(7 downto 0);

			A_lt_B : out std_ulogic;
			A_eq_B : out std_ulogic;
			A_gt_B : out std_ulogic
		);
	end component;

	component sn7485 is
		port (
			A0 : in std_ulogic;
			A1 : in std_ulogic;
			A2 : in std_ulogic;
			A3 : in std_ulogic;

			B0 : in std_ulogic;
			B1 : in std_ulogic;
			B2 : in std_ulogic;
			B3 : in std_ulogic;

			A_lt_B_in : in std_ulogic;
			A_eq_B_in : in std_ulogic;
			A_gt_B_in : in std_ulogic;

			A_lt_B_out : out std_ulogic;
			A_eq_B_out : out std_ulogic;
			A_gt_B_out : out std_ulogic
		);
	end component;

end package;

library ieee;
use ieee.std_logic_1164.all;
use work.addsub4_pkg.all;

entity xor_gate is
	port (
		A : in std_ulogic;
		B : in std_ulogic;

		Z : out std_ulogic
	);
end entity;

-- TODO: Implement the xor_gate architecture

architecture arch of xor_gate is
begin
    Z <= A xor B;
end architecture;
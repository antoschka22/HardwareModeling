library ieee;
use ieee.std_logic_1164.all;
use work.addsub4_pkg.all;

entity halfadder is
	port (
		A : in std_ulogic;
		B : in std_ulogic;

		Sum  : out std_ulogic;
		Cout : out std_ulogic
	);
end entity;

-- TODO: Implement the halfadder architecture using the basic 2-input gates available

architecture arch of halfadder is
begin

    xor_inst : xor_gate
    port map (
        A => A,
        B => B,
        Z => Sum
    );

    and_inst : and_gate
    port map (
        A => A,
        B => B,
        Z => Cout
    );

end architecture;
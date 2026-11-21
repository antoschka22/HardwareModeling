library ieee;
use ieee.std_logic_1164.all;
use work.addsub4_pkg.all;

entity fulladder is
	port (
		A    : in std_ulogic;
		B    : in std_ulogic;
		Cin  : in std_ulogic;

		Sum  : out std_ulogic;
		Cout : out std_ulogic
	);
end entity;

-- TODO: Implement fulladder architecture using structural modeling

architecture arch of fulladder is
    signal ha1_sum  : std_ulogic;
    signal ha1_cout : std_ulogic;
    signal ha2_cout : std_ulogic;
begin

    ha1 : halfadder
    port map (
        A    => A,
        B    => B,
        Sum  => ha1_sum,
        Cout => ha1_cout
    );

    ha2 : halfadder
    port map (
        A    => ha1_sum,
        B    => Cin,
        Sum  => Sum,
        Cout => ha2_cout
    );

    or1 : or_gate
    port map (
        A => ha1_cout,
        B => ha2_cout,
        Z => Cout
    );

end architecture;
library ieee;
use ieee.std_logic_1164.all;
use work.addsub4_pkg.all;

entity addsub4 is
	port (
		A    : in std_ulogic_vector(3 downto 0);
		B    : in std_ulogic_vector(3 downto 0);
		Sub  : in std_ulogic; -- '0': A + B, '1': A - B

		Sum  : out std_ulogic_vector(3 downto 0);
		Cout : out std_ulogic
	);
end entity;

-- Do not change the name of this architecture
architecture arch of addsub4 is

	-- TODO: Declare the required signals
	signal b_xor : std_ulogic_vector(3 downto 0);
    signal c1, c2, c3 : std_ulogic;

begin

	-- TODO: Implement the adder/subtractor using instances of xor_gate and fulladder
	-- XOR gates to invert B when Sub = '1'
    xor0 : xor_gate port map (A => B(0), B => Sub, Z => b_xor(0));
    xor1 : xor_gate port map (A => B(1), B => Sub, Z => b_xor(1));
    xor2 : xor_gate port map (A => B(2), B => Sub, Z => b_xor(2));
    xor3 : xor_gate port map (A => B(3), B => Sub, Z => b_xor(3));

    -- 4 Full Adders chained together (Ripple-Carry)
    fa0 : fulladder
    port map (
        A    => A(0),
        B    => b_xor(0),
        Cin  => Sub,
        Sum  => Sum(0),
        Cout => c1
    );

    fa1 : fulladder
    port map (
        A    => A(1),
        B    => b_xor(1),
        Cin  => c1,
        Sum  => Sum(1),
        Cout => c2
    );

    fa2 : fulladder
    port map (
        A    => A(2),
        B    => b_xor(2),
        Cin  => c2,
        Sum  => Sum(2),
        Cout => c3
    );

    fa3 : fulladder
    port map (
        A    => A(3),
        B    => b_xor(3),
        Cin  => c3,
        Sum  => Sum(3),
        Cout => Cout
    );
end architecture;

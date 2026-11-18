library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity comp8 is
	port (
		A : in std_ulogic_vector(7 downto 0);
		B : in std_ulogic_vector(7 downto 0);

		A_lt_B : out std_ulogic;
		A_eq_B : out std_ulogic;
		A_gt_B : out std_ulogic
	);
end entity;


architecture arch of comp8 is
	-- Internal wires to connect the lower 4-bit comparator to the upper 4-bit comparator
    signal low_lt : std_ulogic;
    signal low_eq : std_ulogic;
    signal low_gt : std_ulogic;
begin

	-- TODO: Implement comp8 using sn7485
	-- compares the lower 4 bits (bits 0 to 3)
    comp_low : entity work.sn7485(ref_obfuscated)
        port map (
            A0 => A(0),
            A1 => A(1),
            A2 => A(2),
            A3 => A(3),

            B0 => B(0),
            B1 => B(1),
            B2 => B(2),
            B3 => B(3),

            -- for the lowest 4 bits, A=B_in must be '1', others '0'
            A_lt_B_in => '0',
            A_eq_B_in => '1',
            A_gt_B_in => '0',

            -- outputs go to internal signals
            A_lt_B_out => low_lt,
            A_eq_B_out => low_eq,
            A_gt_B_out => low_gt
        );

    -- compares the upper 4 bits (bits 4 to 7)
    comp_high : entity work.sn7485(ref_obfuscated)
        port map (
            A0 => A(4),
            A1 => A(5),
            A2 => A(6),
            A3 => A(7),

            B0 => B(4),
            B1 => B(5),
            B2 => B(6),
            B3 => B(7),

            -- cascading inputs come from the lower 4-bit comparator
            A_lt_B_in => low_lt,
            A_eq_B_in => low_eq,
            A_gt_B_in => low_gt,

            -- final 8-bit outputs
            A_lt_B_out => A_lt_B,
            A_eq_B_out => A_eq_B,
            A_gt_B_out => A_gt_B
        );
end architecture;


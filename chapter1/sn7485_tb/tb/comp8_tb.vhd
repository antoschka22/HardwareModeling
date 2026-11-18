library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sn7485_pkg.all;

entity comp8_tb is
end entity;


architecture tb of comp8_tb is

	signal A : std_ulogic_vector(7 downto 0) := (others => '0');
	signal B : std_ulogic_vector(7 downto 0) := (others => '0');
	signal A_lt_B : std_ulogic;
	signal A_eq_B : std_ulogic;
	signal A_gt_B : std_ulogic;

begin

	uut : comp8
	port map (
		A => A,
		B => B,
		A_lt_B => A_lt_B,
		A_eq_B => A_eq_B,
		A_gt_B => A_gt_B
	);

	check : process
		-- Feel free to add constants, variables or subprograms here
		variable exp_lt : std_ulogic;
        variable exp_eq : std_ulogic;
        variable exp_gt : std_ulogic;
	begin

		-- TODO: Implement exhaustive testing for the 8 bit comparator
		-- all possible values for A (0 to 255)
        for i in 0 to 255 loop
            -- all possible values for B (0 to 255)
            for j in 0 to 255 loop

                A <= std_ulogic_vector(to_unsigned(i, 8));
                B <= std_ulogic_vector(to_unsigned(j, 8));

                wait for 1 ns;

                -- calculate expected output
                if (i < j) then
                    exp_lt := '1';
                    exp_eq := '0';
                    exp_gt := '0';
                elsif (i = j) then
                    exp_lt := '0';
                    exp_eq := '1';
                    exp_gt := '0';
                else
                    exp_lt := '0';
                    exp_eq := '0';
                    exp_gt := '1';
                end if;

                -- verify the outputs of comp8
                assert (A_lt_B = exp_lt and A_eq_B = exp_eq and A_gt_B = exp_gt)
                    report "Mismatch for A=" & integer'image(i) & " and B=" & integer'image(j)
                    severity error;

            end loop;
        end loop;

        report "comp8 testbench finished successfully!" severity note;
		wait;
	end process;
end architecture;

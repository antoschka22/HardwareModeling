library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sn7485_pkg.all;

entity sn7485_tb is
end entity;

architecture tb of sn7485_tb is

	signal A : std_ulogic_vector(3 downto 0) := (others => '0');
	signal B : std_ulogic_vector(3 downto 0) := (others => '0');

	signal A_lt_B_in : std_ulogic;
	signal A_eq_B_in : std_ulogic;
	signal A_gt_B_in : std_ulogic;

	signal A_lt_B_out : std_ulogic;
	signal A_eq_B_out : std_ulogic;
	signal A_gt_B_out : std_ulogic;

begin

	uut : sn7485
		port map (
			A0 => A(0),
			A1 => A(1),
			A2 => A(2),
			A3 => A(3),

			B0 => B(0),
			B1 => B(1),
			B2 => B(2),
			B3 => B(3),

			A_lt_B_in => A_lt_B_in,
			A_eq_B_in => A_eq_B_in,
			A_gt_B_in => A_gt_B_in,

			A_lt_B_out => A_lt_B_out,
			A_eq_B_out => A_eq_B_out,
			A_gt_B_out => A_gt_B_out
		);

	check : process
		-- Feel free to add constants, variables or subprograms here
		variable cascade_vec : std_ulogic_vector(2 downto 0);
        variable exp_lt : std_ulogic;
        variable exp_eq : std_ulogic;
        variable exp_gt : std_ulogic;
	begin

		-- TODO: Implement exhaustive testing for the SN7485
		-- Loop through all 16 values of A
        for i in 0 to 15 loop
            -- Loop through all 16 values of B
            for j in 0 to 15 loop
                -- Loop through all 8 combinations of the 3 cascading inputs
                for k in 0 to 7 loop

                    -- Convert loop integers to vectors/bits
                    A <= std_ulogic_vector(to_unsigned(i, 4));
                    B <= std_ulogic_vector(to_unsigned(j, 4));

                    cascade_vec := std_ulogic_vector(to_unsigned(k, 3));
                    A_lt_B_in <= cascade_vec(2);
                    A_eq_B_in <= cascade_vec(1);
                    A_gt_B_in <= cascade_vec(0);

                    -- Wait 1 ns so the signals update and outputs settle
                    wait for 1 ns;

                    -- Determine expected outputs based on SN7485 datasheet truth table
                    if (i > j) then
                        exp_gt := '1';
                        exp_lt := '0';
                        exp_eq := '0';
                    elsif (i < j) then
                        exp_gt := '0';
                        exp_lt := '1';
                        exp_eq := '0';
                    else
                        -- When A = B, the cascading inputs decide the output
                        if (cascade_vec(1) = '1') then
                            -- A_eq_B_in = '1' overrides the other cascading inputs
                            exp_gt := '0';
                            exp_lt := '0';
                            exp_eq := '1';
                        elsif (cascade_vec(2) = '1' and cascade_vec(0) = '0') then
                            -- A_lt_B_in = '1' and A_gt_B_in = '0'
                            exp_gt := '0';
                            exp_lt := '1';
                            exp_eq := '0';
                        elsif (cascade_vec(2) = '0' and cascade_vec(0) = '1') then
                            -- A_lt_B_in = '0' and A_gt_B_in = '1'
                            exp_gt := '1';
                            exp_lt := '0';
                            exp_eq := '0';
                        elsif (cascade_vec(2) = '0' and cascade_vec(0) = '0') then
                            -- Special datasheet case: all cascading inputs are '0' -> both lt and gt become '1'
                            exp_gt := '1';
                            exp_lt := '1';
                            exp_eq := '0';
                        else
                            -- Special datasheet case: both lt_in and gt_in are '1' (and eq_in is '0') -> all '0'
                            exp_gt := '0';
                            exp_lt := '0';
                            exp_eq := '0';
                        end if;
                    end if;

                    -- Check if UUT outputs match our expected values
                    assert (A_lt_B_out = exp_lt and A_eq_B_out = exp_eq and A_gt_B_out = exp_gt)
                        report "Error in SN7485 for A=" & integer'image(i) & 
                               " B=" & integer'image(j) & 
                               " cascade=" & integer'image(k)
                        severity error;

                end loop;
            end loop;
        end loop;

        report "SN7485 testbench finished successfully!" severity note;
		wait;
	end process;

end architecture;

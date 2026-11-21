library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.addsub4_pkg.all;

entity addsub4_tb is
end entity;

architecture tb of addsub4_tb is
	constant N : natural := 4;
	signal A, B, Sum : std_ulogic_vector(N-1 downto 0) := (others => '0');
	signal Sub, Cout : std_ulogic := '0';
begin

	-- Do not change this instance (neither its name nor the component instantiation)
	uut : addsub4
	port map(
		A   => A,
		B   => B,
		Sub => Sub,

		Sum  => Sum,
		Cout => Cout
	);

	-- Stimulus process
	stimulus: process
		-- TODO: implement this procedure!
		procedure test_values(value_a, value_b, value_sub : integer) is
			-- Feel free to add constants, variables or whatever else you deem useful
			variable exp_sum  : integer;
            variable exp_cout : std_ulogic;
            variable got_sum  : integer;
		begin
			-- apply the stimuli
			A <= std_ulogic_vector(to_unsigned(value_a, N));
            B <= std_ulogic_vector(to_unsigned(value_b, N));
            if value_sub = 1 then
                Sub <= '1';
            else
                Sub <= '0';
            end if;

            wait for 10 ns;

			-- assert that Sum is correct
			if value_sub = 0 then
                -- Addition: A + B
                exp_sum := (value_a + value_b) mod 16;
                if (value_a + value_b) > 15 then
                    exp_cout := '1';
                else
                    exp_cout := '0';
                end if;
            else
                -- Subtraction: A - B
                exp_sum := (value_a - value_b) mod 16;
                if value_a >= value_b then
                    exp_cout := '1'; -- No borrow
                else
                    exp_cout := '0'; -- Borrow occurred
                end if;
            end if;

            -- Convert actual Sum output to integer for easy checking
            got_sum := to_integer(unsigned(Sum));

			-- assert that Cout is correct
			if value_sub = 0 then
                assert got_sum = exp_sum
                    report "Testcase " & integer'image(value_a) & " + " & integer'image(value_b) &
                           " FAILED! Expected " & integer'image(exp_sum) & " but got " & integer'image(got_sum)
                    severity error;

                assert Cout = exp_cout
                    report "Testcase " & integer'image(value_a) & " + " & integer'image(value_b) &
                           " FAILED! Expected Cout " & std_ulogic'image(exp_cout) & " but got Cout " & std_ulogic'image(Cout)
                    severity error;
            else
                assert got_sum = exp_sum
                    report "Testcase " & integer'image(value_a) & " - " & integer'image(value_b) &
                           " FAILED! Expected " & integer'image(exp_sum) & " but got " & integer'image(got_sum)
                    severity error;

                assert Cout = exp_cout
                    report "Testcase " & integer'image(value_a) & " - " & integer'image(value_b) &
                           " FAILED! Expected Cout " & std_ulogic'image(exp_cout) & " but got Cout " & std_ulogic'image(Cout)
                    severity error;
            end if;
		end procedure;
	begin

		-- TODO: Exhaustively apply test stimuli
		for s in 0 to 1 loop
            for a_val in 0 to 15 loop
                for b_val in 0 to 15 loop
                    test_values(a_val, b_val, s);
                end loop;
            end loop;
        end loop;

		report "Testbench done";
		wait;
	end process;
end architecture;

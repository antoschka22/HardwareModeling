library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.bin2bcd_pkg.all;

entity bin2bcd_tb is
	generic (
		WIDTH : positive := 8
	);
end entity;

architecture tb of bin2bcd_tb is
	constant DIGITS : positive := bcd_digits(WIDTH);

	signal bin : std_ulogic_vector(WIDTH-1 downto 0) := (others => '0');
	signal bcd : std_ulogic_vector(4*DIGITS-1 downto 0);
begin

	stimulus : process
		-- Feel free to add constants, variables or subprograms here
		variable temp         : natural;
        variable digit_val    : natural;
        variable expected_bcd : std_ulogic_vector(4*DIGITS-1 downto 0);
	begin
			report to_string(WIDTH);
		-- TODO: Exhaustively test the converter for the given WIDTH
        for i in 0 to (2**WIDTH) - 1 loop
            
            bin <= std_ulogic_vector(to_unsigned(i, WIDTH));
            
            wait for 10 ns;

            temp := i;
            for d in 0 to DIGITS - 1 loop
                digit_val := temp mod 10;
                temp      := temp / 10;
                expected_bcd(4 * d + 3 downto 4 * d) := std_ulogic_vector(to_unsigned(digit_val, 4));
            end loop;

            assert bcd = expected_bcd
                report "Mismatch for input " & to_string(i) & 
                       ": got " & to_string(bcd) & 
                       ", expected " & to_string(expected_bcd)
                severity error;

        end loop;
		report "Testbench done";
		wait;
	end process;

	-- Do not change this instance (neither its name nor the component instantiation)
	uut : bin2bcd
	port map (
		bin => bin,
		bcd => bcd
	);

end architecture;


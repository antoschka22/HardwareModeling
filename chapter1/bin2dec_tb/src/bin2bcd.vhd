library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.bin2bcd_pkg.all;

entity bin2bcd is
	port (
		bin : in  std_ulogic_vector;
		bcd : out std_ulogic_vector
	);
end entity;

-- Do not change the name of this architecture
architecture arch of bin2bcd is

	-- TODO: Declare constants and signals you need
	constant BIN_LEN : positive := bin'length;
    constant DIGITS  : positive := bcd_digits(BIN_LEN);
    constant BCD_LEN : positive := 4 * DIGITS;

begin

	-- TODO: Implement the double dabble algorithm
    double_dabble : process(all)
        variable bin_v : std_ulogic_vector(BIN_LEN - 1 downto 0);
        variable bcd_v : unsigned(BCD_LEN - 1 downto 0);
    begin
        bin_v := bin;

        bcd_v := (others => '0');

        for i in BIN_LEN - 1 downto 0 loop

            for d in 0 to DIGITS - 1 loop
                if bcd_v(4 * d + 3 downto 4 * d) >= 5 then
                    bcd_v(4 * d + 3 downto 4 * d) := bcd_v(4 * d + 3 downto 4 * d) + 3;
                end if;
            end loop;

            bcd_v := bcd_v(BCD_LEN - 2 downto 0) & bin_v(i);

        end loop;

        bcd <= std_ulogic_vector(bcd_v);
    end process;
end architecture;


library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;

package bin2bcd_pkg is

	component bin2bcd is
		port (
			bin : in  std_ulogic_vector;
			bcd : out std_ulogic_vector
		);
	end component;

	-- Returns the number of decimal digits required to represent any unsigned number with bin_length bits
	function bcd_digits(bin_length : positive) return positive;

end package;

package body bin2bcd_pkg is

	function bcd_digits(bin_length : positive) return positive is
	begin
		-- the largest value is 2**bin_length - 1, which has the same number of digits as 2**bin_length
		-- log10(2**bin_length) yields something like 10^(x+y) with x int and y in [0,1.0]
		-- determine x as floor of the log and add +1 decimal digit instead of y
		return integer(floor(real(bin_length) * log10(2.0))) + 1;
	end function;

end package body;

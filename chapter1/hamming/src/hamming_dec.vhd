library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity hamming_dec is
	port (
		code    : in  std_ulogic_vector(1 to 7);
		data    : out std_ulogic_vector(3 downto 0);
		err_pos : out std_ulogic_vector(2 downto 0)
	);
end entity;

-- Do not change the name of this architecture
architecture arch of hamming_dec is

	-- TODO: Declare the signals you need
	signal s1, s2, s4 : std_ulogic;	
    signal syndrome   : std_ulogic_vector(2 downto 0);
begin

	-- TODO: Implement the decoder using concurrent statements only (no processes)
	-- Recompute parity bits (even parity check)
    s1 <= code(1) xor code(3) xor code(5) xor code(7);
    s2 <= code(2) xor code(3) xor code(6) xor code(7);
    s4 <= code(4) xor code(5) xor code(6) xor code(7);

    -- combine (s4 is MSB, s1 is LSB)
    syndrome <= s4 & s2 & s1;
    err_pos  <= syndrome;

    -- Extract
    -- Positions in codeword: data(0)->3 ("011"), data(1)->5 ("101"), data(2)->6 ("110"), data(3)->7 ("111")
    data(0) <= not code(3) when syndrome = "011" else code(3);
    data(1) <= not code(5) when syndrome = "101" else code(5);
    data(2) <= not code(6) when syndrome = "110" else code(6);
    data(3) <= not code(7) when syndrome = "111" else code(7);
end architecture;

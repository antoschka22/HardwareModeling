library ieee;
use ieee.std_logic_1164.all;

entity hamming_enc is
	port (
		data : in  std_ulogic_vector(3 downto 0);
		code : out std_ulogic_vector(1 to 7)
	);
end entity;

-- Do not change the name of this architecture
architecture arch of hamming_enc is
begin

	-- TODO: Implement the encoder using a process (behavioral modeling)
	process(data)
        -- Local variable so updates happen immediately inside the process
        variable temp_code : std_ulogic_vector(1 to 7);
        variable p1, p2, p4 : std_ulogic;
    begin
        -- Initialize codeword with 0s at parity positions and place data bits
        temp_code := (others => '0');
        temp_code(3) := data(0);
        temp_code(5) := data(1);
        temp_code(6) := data(2);
        temp_code(7) := data(3);

        p1 := '0';
        p2 := '0';
        p4 := '0';

        -- Calculate parity bits using a simple for-loop over positions 1 to 7
        for i in 1 to 7 loop
            if (i = 1 or i = 3 or i = 5 or i = 7) then
                p1 := p1 xor temp_code(i);
            end if;
            if (i = 2 or i = 3 or i = 6 or i = 7) then
                p2 := p2 xor temp_code(i);
            end if;
            if (i = 4 or i = 5 or i = 6 or i = 7) then
                p4 := p4 xor temp_code(i);
            end if;
        end loop;

        -- Put parity bits into their power-of-2 positions
        temp_code(1) := p1;
        temp_code(2) := p2;
        temp_code(4) := p4;

        -- Assign finished codeword to output signal
        code <= temp_code;
    end process;
end architecture;

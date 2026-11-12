library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.hamming_pkg.all;

entity hamming_tb is
end entity;

architecture tb of hamming_tb is
	-- sender side
	signal data_tx : std_ulogic_vector(3 downto 0) := (others => '0');
	signal code_tx : std_ulogic_vector(1 to 7);

	-- receiver side
	signal code_rx : std_ulogic_vector(1 to 7) := (others => '0');
	signal data_rx : std_ulogic_vector(3 downto 0);
	signal err_pos : std_ulogic_vector(2 downto 0);
begin

	stimulus : process
		-- Feel free to add constants, variables or subprograms here
		variable d_val         : std_ulogic_vector(3 downto 0);
        variable expected_code : std_ulogic_vector(1 to 7);
        variable corrupted_code: std_ulogic_vector(1 to 7);
        variable expected_err  : std_ulogic_vector(2 downto 0);
	begin

		-- TODO: Exhaustively test the encoder, and the decoder with all codewords and all their single-bit errors
		-- Loop through all 16 possible 4-bit data words
        for i in 0 to 15 loop
            -- Convert loop index i to a 4-bit vector
            d_val := std_ulogic_vector(to_unsigned(i, 4));
            data_tx <= d_val;

            -- Calculate the expected codeword independently
            expected_code(3) := d_val(0);
            expected_code(5) := d_val(1);
            expected_code(6) := d_val(2);
            expected_code(7) := d_val(3);
            expected_code(1) := d_val(0) xor d_val(1) xor d_val(3);
            expected_code(2) := d_val(0) xor d_val(2) xor d_val(3);
            expected_code(4) := d_val(1) xor d_val(2) xor d_val(3);

            -- Test Encoder and error-free Decoder (0 flipped bits)
            code_rx <= expected_code;
            wait for 10 ns;

            -- Verify Encoder output
            assert (code_tx = expected_code)
                report "Encoder output wrong for data " & to_string(d_val)
                severity error;

            -- Verify Decoder output when there is no error
            assert (data_rx = d_val and err_pos = "000")
                report "Decoder failed on error-free codeword for data " & to_string(d_val)
                severity error;

            -- Test Decoder with every possible single-bit error (positions 1 to 7)
            for pos in 1 to 7 loop
                corrupted_code := expected_code;
                -- Flip the bit at position pos
                corrupted_code(pos) := not expected_code(pos);

                code_rx <= corrupted_code;
                wait for 10 ns;

                -- Expected error position as a 3-bit vector
                expected_err := std_ulogic_vector(to_unsigned(pos, 3));

                -- Verify Decoder recovers original data and reports exact error position
                assert (data_rx = d_val and err_pos = expected_err)
                    report "Decoder failed for error at position " & integer'image(pos)
                    severity error;
            end loop;

        end loop;

		report "Testbench done";
		wait;
	end process;

	-- Do not change these instances (neither their names nor the component instantiations)
	uut_enc : hamming_enc
	port map (
		data => data_tx,
		code => code_tx
	);

	uut_dec : hamming_dec
	port map (
		code    => code_rx,
		data    => data_rx,
		err_pos => err_pos
	);

end architecture;

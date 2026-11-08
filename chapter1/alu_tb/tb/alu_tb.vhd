library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.alu_pkg.all;

entity alu_tb is
	generic (
		DATA_WIDTH : positive := 32
	);
end entity;

architecture tb of alu_tb is

	signal op   : alu_op_t := ALU_NOP;
	signal a, b : std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
	signal r    : std_ulogic_vector(DATA_WIDTH-1 downto 0);
	signal o    : std_ulogic;

begin

	alu_inst : alu
	generic map (
		DATA_WIDTH => DATA_WIDTH
	)
	port map (
		op => op,
		a  => a,
		b  => b,
		r  => r,
		o  => o
	);

	stimuli : process
	begin

		-- TODO: Apply your stimuli and check the outputs here
        -- 1. ALU_NOP: R = B, O = don't care
        op <= ALU_NOP;
        a  <= x"12345678";
        b  <= x"87654321";
        wait for 10 ns;
        assert r = x"87654321" report "ALU_NOP test 1 failed" severity error;

        a  <= x"FFFFFFFF";
        b  <= x"00000000";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_NOP test 2 failed" severity error;

        -- 2. ALU_SLT: Signed comparison (A < B ? 1 : 0)
        op <= ALU_SLT;
        -- -1 < 1 is true in signed arithmetic
        a  <= x"FFFFFFFF";
        b  <= x"00000001";
        wait for 10 ns;
        assert r = x"00000001" report "ALU_SLT negative < positive failed" severity error;

        -- 1 < -1 is false in signed arithmetic
        a  <= x"00000001";
        b  <= x"FFFFFFFF";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_SLT positive < negative failed" severity error;

        -- Equal numbers: 5 < 5 is false (checks < vs <= bug)
        a  <= x"00000005";
        b  <= x"00000005";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_SLT equal values failed" severity error;

        -- Min signed (-2^31) < Max signed (2^31 - 1) -> true
        a  <= x"80000000";
        b  <= x"7FFFFFFF";
        wait for 10 ns;
        assert r = x"00000001" report "ALU_SLT min < max failed" severity error;

        -- 3. ALU_SLTU: Unsigned comparison (A < B ? 1 : 0)
        op <= ALU_SLTU;
        -- 0xFFFFFFFF < 1 is false in unsigned arithmetic
        a  <= x"FFFFFFFF";
        b  <= x"00000001";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_SLTU max < 1 failed" severity error;

        -- 1 < 0xFFFFFFFF is true in unsigned arithmetic
        a  <= x"00000001";
        b  <= x"FFFFFFFF";
        wait for 10 ns;
        assert r = x"00000001" report "ALU_SLTU 1 < max failed" severity error;

        -- Equal values -> false
        a  <= x"80000000";
        b  <= x"80000000";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_SLTU equal values failed" severity error;

        -- 4. ALU_SLL: Shift left logical by B(4 downto 0)
        op <= ALU_SLL;
        -- Shift 1 left by 4 -> 16
        a  <= x"00000001";
        b  <= x"00000004";
        wait for 10 ns;
        assert r = x"00000010" report "ALU_SLL shift by 4 failed" severity error;

        -- Shift by 31 -> moves LSB to MSB
        a  <= x"00000001";
        b  <= x"0000001F";
        wait for 10 ns;
        assert r = x"80000000" report "ALU_SLL shift by 31 failed" severity error;

        -- Upper bits of A must be shifted out (not rotated to LSBs!)
        a  <= x"F0000001";
        b  <= x"00000004";
        wait for 10 ns;
        assert r = x"00000010" report "ALU_SLL shift vs rotate failed" severity error;

        -- Upper bits of B must be ignored: B = 0xFFFFFFE0 has B(4 downto 0) = 00000 (0)
        a  <= x"12345678";
        b  <= x"FFFFFFE0";
        wait for 10 ns;
        assert r = x"12345678" report "ALU_SLL ignore upper bits of B failed" severity error;

        -- 5. ALU_SRL: Shift right logical by B(4 downto 0)
        op <= ALU_SRL;
        -- Shift negative number right by 4 -> must zero-extend (not sign-extend)
        a  <= x"80000000";
        b  <= x"00000004";
        wait for 10 ns;
        assert r = x"08000000" report "ALU_SRL shift by 4 failed" severity error;

        -- Shift by 31 -> MSB moves to LSB
        a  <= x"80000000";
        b  <= x"0000001F";
        wait for 10 ns;
        assert r = x"00000001" report "ALU_SRL shift by 31 failed" severity error;

        -- Lower bits of A must be shifted out (not rotated to MSBs)
        a  <= x"8000000F";
        b  <= x"00000004";
        wait for 10 ns;
        assert r = x"08000000" report "ALU_SRL shift vs rotate failed" severity error;

        -- Ignore upper bits of B: B(4 downto 0) = 1
        a  <= x"00000002";
        b  <= x"00000021";
        wait for 10 ns;
        assert r = x"00000001" report "ALU_SRL ignore upper bits of B failed" severity error;

        -- 6. ALU_SRA: Shift right arithmetic by B(4 downto 0)
        op <= ALU_SRA;
        -- Negative number shifted right by 4 -> must fill with 1s (sign extension)
        a  <= x"80000000";
        b  <= x"00000004";
        wait for 10 ns;
        assert r = x"F8000000" report "ALU_SRA negative number failed" severity error;

        -- Positive number shifted right by 4 -> must fill with 0s
        a  <= x"40000000";
        b  <= x"00000004";
        wait for 10 ns;
        assert r = x"04000000" report "ALU_SRA positive number failed" severity error;

        -- Ignore upper bits of B: B(4 downto 0) = 0
        a  <= x"80000000";
        b  <= x"00000020";
        wait for 10 ns;
        assert r = x"80000000" report "ALU_SRA ignore upper bits of B failed" severity error;

        -- 7. ALU_ADD: Signed addition + Overflow flag O
        op <= ALU_ADD;
        -- Normal addition: 10 + 20 = 30, no overflow
        a  <= x"0000000A";
        b  <= x"00000014";
        wait for 10 ns;
        assert r = x"0000001E" report "ALU_ADD basic result failed" severity error;
        assert o = '0'         report "ALU_ADD basic overflow failed" severity error;

        -- Positive + Positive = Negative -> Overflow (O = '1')
        a  <= x"7FFFFFFF";
        b  <= x"00000001";
        wait for 10 ns;
        assert r = x"80000000" report "ALU_ADD pos overflow result failed" severity error;
        assert o = '1'         report "ALU_ADD pos overflow flag failed" severity error;

        -- Negative + Negative = Positive -> Overflow (O = '1')
        a  <= x"80000000";
        b  <= x"80000000";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_ADD neg overflow result failed" severity error;
        assert o = '1'         report "ALU_ADD neg overflow flag failed" severity error;

        -- Negative + Negative = Negative -> No overflow (O = '0', even with carry out)
        a  <= x"FFFFFFFF"; -- -1
        b  <= x"FFFFFFFF"; -- -1
        wait for 10 ns;
        assert r = x"FFFFFFFE" report "ALU_ADD -1 + -1 result failed" severity error;
        assert o = '0'         report "ALU_ADD -1 + -1 overflow flag failed" severity error;

        -- 8. ALU_SUB: Signed subtraction + Overflow flag O
        op <= ALU_SUB;
        -- Normal subtraction: 20 - 10 = 10, no overflow
        a  <= x"00000014";
        b  <= x"0000000A";
        wait for 10 ns;
        assert r = x"0000000A" report "ALU_SUB basic result failed" severity error;
        assert o = '0'         report "ALU_SUB basic overflow failed" severity error;

        -- Positive - Negative = Negative -> Overflow (O = '1')
        a  <= x"7FFFFFFF";
        b  <= x"FFFFFFFF"; -- -1
        wait for 10 ns;
        assert r = x"80000000" report "ALU_SUB pos-neg overflow result failed" severity error;
        assert o = '1'         report "ALU_SUB pos-neg overflow flag failed" severity error;

        -- Negative - Positive = Positive -> Overflow (O = '1')
        a  <= x"80000000";
        b  <= x"00000001";
        wait for 10 ns;
        assert r = x"7FFFFFFF" report "ALU_SUB neg-pos overflow result failed" severity error;
        assert o = '1'         report "ALU_SUB neg-pos overflow flag failed" severity error;

        -- Negative - Negative -> No overflow (O = '0')
        a  <= x"80000000";
        b  <= x"FFFFFFFF";
        wait for 10 ns;
        assert r = x"80000001" report "ALU_SUB neg-neg result failed" severity error;
        assert o = '0'         report "ALU_SUB neg-neg overflow flag failed" severity error;

        -- 9. ALU_NAND: not(A and B)
        op <= ALU_NAND;
        a  <= x"FFFF0000";
        b  <= x"FF00FF00";
        wait for 10 ns;
        assert r = x"00FFFFFF" report "ALU_NAND test 1 failed" severity error;

        a  <= x"AAAAAAAA";
        b  <= x"55555555";
        wait for 10 ns;
        assert r = x"FFFFFFFF" report "ALU_NAND test 2 failed" severity error;

        -- 10. ALU_NOR: not(A or B)
        op <= ALU_NOR;
        a  <= x"FFFF0000";
        b  <= x"FF00FF00";
        wait for 10 ns;
        assert r = x"000000FF" report "ALU_NOR test 1 failed" severity error;

        a  <= x"AAAAAAAA";
        b  <= x"55555555";
        wait for 10 ns;
        assert r = x"00000000" report "ALU_NOR test 2 failed" severity error;

        -- 11. ALU_XOR: A xor B
        op <= ALU_XOR;
        a  <= x"FFFF0000";
        b  <= x"FF00FF00";
        wait for 10 ns;
        assert r = x"00FFFF00" report "ALU_XOR test 1 failed" severity error;

        a  <= x"AAAAAAAA";
        b  <= x"55555555";
        wait for 10 ns;
        assert r = x"FFFFFFFF" report "ALU_XOR test 2 failed" severity error;
		
		report "Testbench done";
		wait;
	end process;
end architecture;

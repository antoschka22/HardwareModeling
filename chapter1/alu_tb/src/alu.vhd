library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.math_pkg.all;
use work.alu_pkg.all;

-- Changes you make to this file are ignored during automatic testing (we test against our own ALU implementations).
entity alu is
	generic (
		DATA_WIDTH : positive := 32
	);
	port (
		op   : in  alu_op_t;
		a, b : in  std_ulogic_vector(DATA_WIDTH-1 downto 0);
		r    : out std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
		o    : out std_ulogic := '0'
	);
end entity;

architecture arch of alu is
begin
	process(all)
        variable res_v   : std_ulogic_vector(DATA_WIDTH-1 downto 0);
        variable shamt_v : natural;
    begin
        -- Default assignments to avoid latches
        res_v   := (others => '0');
        o       <= '0';
        shamt_v := to_integer(unsigned(b(log2c(DATA_WIDTH)-1 downto 0)));

        case op is
            when ALU_NOP =>
                res_v := b;

            when ALU_SLT =>
                if signed(a) < signed(b) then
                    res_v(0) := '1';
                end if;

            when ALU_SLTU =>
                if unsigned(a) < unsigned(b) then
                    res_v(0) := '1';
                end if;

            when ALU_SLL =>
                res_v := std_ulogic_vector(shift_left(unsigned(a), shamt_v));

            when ALU_SRL =>
                res_v := std_ulogic_vector(shift_right(unsigned(a), shamt_v));

            when ALU_SRA =>
                res_v := std_ulogic_vector(shift_right(signed(a), shamt_v));

            when ALU_ADD =>
                res_v := std_ulogic_vector(signed(a) + signed(b));
                if (a(DATA_WIDTH-1) = b(DATA_WIDTH-1)) and (a(DATA_WIDTH-1) /= res_v(DATA_WIDTH-1)) then
                    o <= '1';
                end if;

            when ALU_SUB =>
                res_v := std_ulogic_vector(signed(a) - signed(b));
                if (a(DATA_WIDTH-1) /= b(DATA_WIDTH-1)) and (a(DATA_WIDTH-1) /= res_v(DATA_WIDTH-1)) then
                    o <= '1';
                end if;

            when ALU_NAND =>
                res_v := not (a and b);

            when ALU_NOR =>
                res_v := not (a or b);

            when ALU_XOR =>
                res_v := a xor b;
        end case;

        r <= res_v;
    end process;
end architecture;

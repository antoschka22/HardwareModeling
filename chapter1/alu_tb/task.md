
# ALU (Arithmetic logic unit) Testbench

**Points:** 1 `|` **Keywords**: numeric_std, testbench, verification

[[_TOC_]]

In this task you will implement a testbench that finds bugs in a 32-bit ALU.



## Background

Arithmetic logic units (ALUs) are combinational circuits that perform arithmetic and bitwise logic operations on integers.
They are an essential part of every processor.

A testbench is only useful if it detects faulty designs.
However, often even a simple combinational unit can not be tested exhaustively (that is for all input combinations) due to the sheer number of combinations for common data widths of 32 or more bits.
This is often not necessary though.
Instead, one can foten assume that there exists a certain symmetry or regularity over a majority of inputs, and only a few edge cases need distinct handling.
In this task you will practice identifying such edge cases by constructing input stimuli for a 32-bit ALU.




## Description

Your task is to create a testbench, `alu_tb`, that checks whether a given ALU implementation is correct.
The ALU under test has the interface below.


```vhdl
component alu is
	generic (
		DATA_WIDTH : positive := 32
	);
	port (
		op   : in  alu_op_t;
		a, b : in  std_ulogic_vector(DATA_WIDTH-1 downto 0);
		r    : out std_ulogic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
		o    : out std_ulogic := '0'
	);
end component;
```


The `alu` component is located in the package [`alu_pkg`](src/alu_pkg.vhd), which also declares the enumerated type used for the `op` input.
The generic `DATA_WIDTH` defines the widths of the two operands `A` and `B` as well as the result output `R`.
Your testbench uses `DATA_WIDTH = 32`.
The ALU also features the output flag `O`, which is set when an overflow occurs (for operations where this is possible).


The supported operations of the ALU are defined in the following table:

|op       | R                       |  O                                           |
|---------|-------------------------|----------------------------------------------|
|ALU_NOP  | B                       |  don't care                                  |
|ALU_SLT  | A < B ? 1 : 0, signed   |  don't care                                  |
|ALU_SLTU | A < B ? 1 : 0, unsigned |  don't care                                  |
|ALU_SLL  | A sll B(x downto 0)     |  don't care                                  |
|ALU_SRL  | A srl B(x downto 0)     |  don't care                                  |
|ALU_SRA  | A sra B(x downto 0)     |  don't care                                  |
|ALU_ADD  | A + B, signed           |  sign(A) = sign(B) and sign(A) /= sign(A+B)  |
|ALU_SUB  | A - B, signed           |  sign(A) /= sign(B) and sign(A) /= sign(A-B) |
|ALU_NAND | not(A and B)            |  don't care                                  |
|ALU_NOR  | not(A or B)             |  don't care                                  |
|ALU_XOR  | A xor B                 |  don't care                                  |

- The comparison results of `ALU_SLT` and `ALU_SLTU` are zero-extended to `DATA_WIDTH` bits, i.e., all bits of `R` except bit 0 are `'0'`.
- `sll` (shift left logical), `srl` (shift right logical) and `sra` (shift right arithmetical) shift `A` by the amount given in the lower bits of `B`, treated as an unsigned number.
  The remaining bits of `B` are ignored.
- `x = log2(DATA_WIDTH) - 1`, i.e., for 32 bits the shift amount is `B(4 downto 0)`.
- "don't care" means that the ALU may output an arbitrary value at `O` for this operation.




## Testbench

Implement the testbench in [alu_tb.vhd](tb/alu_tb.vhd).
The signal declarations and the ALU instance are already provided.
Your testbench shall apply stimuli to the ALU and compare its outputs against the expected values (which you have to determine yourself).
Which and how many stimuli you apply is up to you, as long as your testbench is able to detect *any* mismatch between the specified and the observed behavior.
Note that we will only test your testbench against a 32-bit alu.
Hence, it suffices to use 32-bit stimuli only.

**Requirements**:

- Report every mismatch with an assertion of severity `error` (e.g., `assert r = expected report "..." severity error;`).
  Do **not** use any other severity type for reporting detected errors and do not terminate the testbench early when you detect an error.
- Your testbench must not report any errors (or warnings) for a correct ALU.
- Do not check `O` for operations where it is "don't care" as a synthesizable DUT (i.e., one that can be implemented as a real circuit) might provide *any* value and in particular not the "don't care" value from IEEE 1164.
- Leave the `DATA_WIDTH` generic of the ALU instance connected to the testbench generic. Other than that, leave the ALU instantiation as is.
- Don't change any entity or architecture name.

The file [alu.vhd](src/alu.vhd) contains an empty skeleton for an actual ALU.
You can modify this file to have a unit under test as a sanity check.
However, a word of caution: a passing testbench alone tells you nothing about whether bugs would be detected.
It is your responsibility to check this, e.g., by temporarily introducing bugs into your ALU and verifying that your testbench reports them.
Think about which mistakes are likely and which stimuli (corner cases!) are needed to reveal them.
Note that any changes you make to [`alu.vhd`](src/alu.vhd) will be discarded by the automatic testing.

After the submission, we will simulate your testbench with the correct ALU and with a set of faulty ALUs, each violating the specification.
Your testbench must pass for the correct ALU and report at least one error for every faulty one.



## Deliverables

- **Implement**: [`alu_tb.vhd`](tb/alu_tb.vhd)


[Return to main page](../../README.md)
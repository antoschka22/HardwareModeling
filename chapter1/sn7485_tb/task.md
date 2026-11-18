
# SN7485 4-bit Magnitude Comparator - Testbench

**Points:** 2 `|` **Keywords**: datasheet, testbench, exhaustive testing, verification, structural modeling

[[_TOC_]]

Your task is to design a fully compatible VHDL **testbench** for the [SN7485](https://www.ti.com/lit/ds/symlink/sn74ls85.pdf) IC (a 4-bit magnitude comparator) based on its datasheet.
In a second step you use the provided, obfuscated SN7485 to build an 8-bit comparator and write an exhaustive testbench for it as well.



## Background

The SN7485 is part of the well-known SN7400 series of logic ICs.
Its purpose is to compare two (unsigned) 4-bit binary values `A = A3 A2 A1 A0` and `B = B3 B2 B1 B0`, and to indicate whether

  1. `A` is greater than `B`
  2. `A` is equal to `B`
  3. `A` is less than `B`

via its outputs `A<B_out`, `A=B_out` and `A>B_out`.

Additionally, it features three inputs `A<B_in`, `A=B_in`, and `A>B_in` to allow cascading multiple ICs to compare wider values.

An obfuscated reference architecture for the `sn7485` entity is already provided in [`src/sn7485_obfuscated.vhd`](src/sn7485_obfuscated.vhd).
You must **not** modify it, but instead use it as the device-under-test for your testbench.




## Description

In a first step, carefully study the relevant parts of the SN7485's [datasheet](https://www.ti.com/lit/ds/symlink/sn74ls85.pdf).
It is your task as a digital designer to judge which parts of the datasheet are relevant for a **functional** model of it (you will not need the full 23 pages).

Below you can find the entity declaration of the `sn7485`, which you will be using as the unit under test in your testbench.


```vhdl
entity sn7485 is
	port (
		A0 : in std_ulogic;
		A1 : in std_ulogic;
		A2 : in std_ulogic;
		A3 : in std_ulogic;

		B0 : in std_ulogic;
		B1 : in std_ulogic;
		B2 : in std_ulogic;
		B3 : in std_ulogic;

		A_lt_B_in : in std_ulogic;
		A_eq_B_in : in std_ulogic;
		A_gt_B_in : in std_ulogic;

		A_lt_B_out : out std_ulogic;
		A_eq_B_out : out std_ulogic;
		A_gt_B_out : out std_ulogic
	);
end entity;
```


**Write an exhaustive testbench for the `sn7485`** in [`tb/sn7485_tb.vhd`](tb/sn7485_tb.vhd).
Exhaustive means that you have to test **all** possible input combinations for all inputs and check whether the outputs are correct according to the datasheet.
Use assertions of severity `error` for these checks and generate sensible reports.


After you have verified your testbench against the provided `sn7485` reference, use the SN7485 to implement an **8-bit magnitude comparator** in [`src/comp8.vhd`](src/comp8.vhd).
You can find the entity declaration of the `comp8` below.


```vhdl
entity comp8 is
	port (
		A : in std_ulogic_vector(7 downto 0);
		B : in std_ulogic_vector(7 downto 0);

		A_lt_B : out std_ulogic;
		A_eq_B : out std_ulogic;
		A_gt_B : out std_ulogic
	);
end entity;
```


The interface of the 8-bit comparator should be quite self-explanatory.
Instead of the single-bit input signals that the `sn7485` entity uses, the 8-bit comparator features 8 bit wide vectors for the inputs `A` and `B`.
The desired functionality is an extension of the behavior of the 4-bit comparator to 8-bit (except for the cascading inputs).
Note that your implementation of the 8-bit comparator **must** use instances of the provided reference `sn7485`.
To do so, instantiate it explicitly as `entity work.sn7485(ref_obfuscated)`.
Do not use a component instantiation or omit the architecture name, since this would bind an arbitrary architecture of the `sn7485` (e.g., your own one in [`src/sn7485_arch.vhd`](src/sn7485_arch.vhd)).


**Write an exhaustive testbench for `comp8`** in [`tb/comp8_tb.vhd`](tb/comp8_tb.vhd).
Again, exhaustively test all possible input combinations (both 8-bit operands) and verify the outputs using assertions (with severity `error`).




## Testbench

This task contains two testbenches in [`tb/sn7485_tb.vhd`](tb/sn7485_tb.vhd) and [`tb/comp8_tb.vhd`](tb/comp8_tb.vhd).
Since you cannot simply run `vsim` or `gsim` without specifying the actual testcase, use the [`Makefile`](Makefile) targets `{sn7485,sn7485_user,comp8}_{vsim,gsim}[_gui]` to run them.

Note: The architecture in [`src/sn7485_obfuscated.vhd`](src/sn7485_obfuscated.vhd) is a working (correct) implementation.
It is used by the `sn7485_{gsim,vsim}[_gui]` targets.
Your testbench must be written such that it would detect an incorrect implementation, i.e., it must check the outputs against the expected values from the datasheet and **not** simply trust the DUT.
Furthermore, since the provided reference is correct, a passing testbench run for it does not imply that your testbench is correct, as its error detecting behavior is not tested by the reference.

To assist you in this, there is an empty architecture of the `sn7485` entity in [`src/sn7485_arch.vhd`](src/sn7485_arch.vhd) which you can use to create faulty versions of the unit under test.
This is really for you though, we will not check the content of this file and it is not mandatory to implement something in it.
You can use it in simulations via the `sn7485_user_{gsim,vsim}[_gui]` targets.

The selection of the architecture is done by the configurations in the `conf` directory, which bind the `uut` instance in your testbench.
Hence, do **neither** change the `uut : sn7485` component instantiation in [`tb/sn7485_tb.vhd`](tb/sn7485_tb.vhd), nor the `uut : comp8` instantiation in the respective testbench.



## Deliverables

- **Implement**: [`comp8.vhd`](src/comp8.vhd)

- **Implement**: [`comp8_tb.vhd`](tb/comp8_tb.vhd)

- **Implement**: [`sn7485_tb.vhd`](tb/sn7485_tb.vhd)


[Return to main page](../../README.md)
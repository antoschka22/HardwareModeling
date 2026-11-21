
# Structural Adder/Subtractor

**Points:** 2 `|` **Keywords**: structural modeling, combinational logic, testbench

[[_TOC_]]

Your task is to create a 4-bit ripple-carry adder/subtractor using **structural modeling**, and to verify it with an exhaustive testbench.



## Description

Start by checking out the [Wikipedia article](https://en.wikipedia.org/wiki/Adder_(electronics)) about adders.
Then, have a look at the [`addsub4_pkg`](src/addsub4_pkg.vhd) package and the components it declares.
For each of these components, you have to implement corresponding entities and architectures in the respective file (e.g., the entity and architecture of the `and_gate` component goes into [and_gate.vhd](src/and_gate.vhd)).
We recommend that you implement the components in the following order:

1. Start with the basic logic gates (i.e., the `and_gate`, the `xor_gate` and the `or_gate` components)

2. Next, implement the `halfadder` in [halfadder.vhd](src/halfadder.vhd). Do this by creating instances of the basic logic gates and connecting them accordingly.

3. Instantiate and connect two half adders and an OR gate in order to implement the `fulladder` in [fulladder.vhd](src/fulladder.vhd).
  As a reference, consider the following circuit diagram of a full adder:


![Full Adder](.mdata/fulladder.svg)

4. Connect four full adders to create a [4-bit ripple-carry adder](https://en.wikipedia.org/wiki/Adder_(electronics)#Ripple-carry_adder) and extend it such that it can also subtract.
This adder/subtractor shall be implemented in the architecture `arch` of the `addsub4` entity in [addsub4.vhd](src/addsub4.vhd) (do not rename the architecture).


```vhdl
entity addsub4 is
	port (
		A    : in std_ulogic_vector(3 downto 0);
		B    : in std_ulogic_vector(3 downto 0);
		Sub  : in std_ulogic; -- '0': A + B, '1': A - B

		Sum  : out std_ulogic_vector(3 downto 0);
		Cout : out std_ulogic
	);
end entity;
```


The input `Sub` selects the operation:

| `Sub` | `Sum`                | `Cout`                                        |
|-------|----------------------|-----------------------------------------------|
| `'0'` | `A + B` (4 bit)      | carry out of the MSB (i.e., `A + B` > 15)     |
| `'1'` | `A - B` (4 bit)      | carry out of the MSB (i.e., no borrow, `A` >= `B`) |

Recall that in two's complement `-B = not(B) + 1`, and hence `A - B = A + not(B) + 1`.
Your adder/subtractor shall exploit this, using only the components from the package (think about how you can implement the negation of `B` using only the given gates).

`Cout` is the carry output of the most significant full adder, for both operations (add and sub). Note that, when subtracting, this means that `Cout = '1'` signals that no borrow occurred (e.g., `5 - 3` yields `Cout = '1'`, while `3 - 5` yields `Cout = '0'`).

Do not use any arithmetic operators or behavioral descriptions in `addsub4`, `fulladder` and `halfadder`. They must consist of component instances only.




## Testbench

To validate the correctness of your adder/subtractor, implement an **exhaustive** testbench for your `addsub4` entity.
In particular, you must test your implementation by applying **all** possible input combinations for `A`, `B` and `Sub` while checking if `Sum` and `Cout` are correct.

You are already provided with a template for this testbench in [`tb/addsub4_tb.vhd`](tb/addsub4_tb.vhd).
It already contains the signal declarations and the `uut` instance. Do **not** change this instance.

In this template you will find the skeleton of the `test_values` procedure.
Implement it such that it applies its integer parameters `value_a`, `value_b` and `value_sub` to the UUT, waits for some time (e.g., `wait for 10 ns;`), and then checks if the generated outputs are correct.
Do not modify the signature of this procedure.

Determine the expected values for each stimulus applied stimulus yourself and in the testbench, i.e., do **not** compute them using your `addsub4` or any other instance of your components.
The checks shall happen via assertions with severity `error`.
If an assertion fails, it shall report a meaningful message, for example (for `value_a=4`, `value_b=7`, `value_sub=1`):

```vhdl
  "Testcase 4 - 7 FAILED! Expected 13 but got 12"
  "Testcase 4 - 7 FAILED! Expected Cout 0 but got Cout 1"
```

Your testbench must not report any errors (or warnings) for a correct `addsub4`.
Do not terminate the testbench early when you detect an error.

After the submission, we will run your testbench against our correct reference implementation and against a set of faulty adder/subtractors, each containing a mistake that could easily slip into a structural design.
Your testbench must pass for the correct implementation and report at least one error for every faulty one.
Furthermore, we will check that it actually applies all input combinations.
Note that your own `addsub4` will be tested with our reference testbench.

In case you use the wave form viewer, you can save your configuration in `addsub4_wave.do` for `vsim_gui`, or in `addsub4_wave.gtkw` for `gsim_gui`, respectively.



## Deliverables

- **Implement**: [`addsub4.vhd`](src/addsub4.vhd)

- **Implement**: [`and_gate.vhd`](src/and_gate.vhd)

- **Implement**: [`fulladder.vhd`](src/fulladder.vhd)

- **Implement**: [`halfadder.vhd`](src/halfadder.vhd)

- **Implement**: [`or_gate.vhd`](src/or_gate.vhd)

- **Implement**: [`xor_gate.vhd`](src/xor_gate.vhd)

- **Implement**: [`addsub4_tb.vhd`](tb/addsub4_tb.vhd)


[Return to main page](../../README.md)
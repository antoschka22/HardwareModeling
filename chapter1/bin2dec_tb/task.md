
# Binary to BCD Converter

**Points:** 2 `|` **Keywords**: unconstrained types, testbench, generics, hardware vs. software

[[_TOC_]]

Your task is to implement a binary to BCD converter for inputs of arbitrary width using the *double dabble* algorithm, and to write a testbench for it.
You will see that the same function can be described very differently, depending on whether the description is meant to become hardware or to verify hardware.



## Background

In [binary-coded decimal](https://en.wikipedia.org/wiki/Binary-coded_decimal) (BCD) representation, each decimal digit of a number is encoded separately using 4 bits.
For example, the number 219 (`"11011011"` in binary) is represented by the three BCD digits `"0010_0001_1001"`.
BCD is commonly used to drive numeric displays, such as the seven-segment displays on the FPGA board we will use later in this course.

In software, you would convert a number to its decimal digits by repeatedly computing the remainder and the quotient of a division by 10.
In hardware, however, dividers are large and slow, and a division-based circuit grows quickly with the input width.
The [double dabble](https://en.wikipedia.org/wiki/Double_dabble) algorithm instead only needs shifts, comparisons and additions of small constants:

1. Start with all BCD digits set to zero.
2. Repeat the following steps once for every bit of the binary input, starting with its most significant bit:
    1. Add 3 to each BCD digit that is greater than or equal to 5.
    2. Shift the BCD digits one bit to the left and shift the next input bit into the least significant bit of the lowest BCD digit.

The trick is that a shift doubles the value of every digit. A digit `>= 5` would hence become `>= 10`, i.e., it would no longer be a valid decimal digit.
Adding 3 beforehand (which is doubled to 6 by the shift) makes the excess of the digit overflow into the next digit, just as a carry does in decimal addition.

For example, consider the case of the decimal number `14` (binary `1110`).
After the third iteration of the algorithm, the lower BCD digit contains `0111` (decimal `7`).
A single BCD digit must not be greater than 9 (as a decimal digit cannot be).
However, the following left-shift by one place would make the lowest BCD digit hold `1110` (`14`).
So we add `3` to the BCD digit before the shift such that the leading BCD digit overflows into the next BCD digit (i.e., the next decimal digit).
In particular: `0111+0011` (`7+3`) yields `1010` which, after shifting by one digit, results in `0001 0100`.
Interpreted as BCD this is exactly `14`.

Refer to the Wikipedia article for a step-by-step example.




## Description

Implement the `bin2bcd` entity in the architecture `arch` in [bin2bcd.vhd](src/bin2bcd.vhd) (do not rename the architecture).


```vhdl
entity bin2bcd is
	port (
		bin : in  std_ulogic_vector;
		bcd : out std_ulogic_vector
	);
end entity;
```


Both ports are **unconstrained**, i.e., their lengths are determined by the signals connected to them.
Your implementation must work for an arbitrary length of `bin`.
The length of `bcd` is four times the number of decimal digits needed to represent the largest value of `bin`.
The package [`bin2bcd_pkg`](src/bin2bcd_pkg.vhd) provides the function `bcd_digits` to compute this number of digits.
Use the attributes of array types (e.g., `'length`) to derive the sizes of your internal vectors.
The least significant BCD digit is located at the four least significant bits of `bcd`.

Since your design describes **hardware**, use the double dabble algorithm described above.
The following constructs are therefore **not allowed** in [`bin2bcd.vhd`](src/bin2bcd.vhd), and we will check this automatically:

- the operators `mod`, `rem` and `/`
- the function `to_integer`
- signals and variables of type `integer`, `natural` or `positive` (constants and loop parameters are fine)

Use `unsigned` vectors and the operations of `numeric_std` on them instead (`+`, comparisons, `shift_left`, ...).




## Testbench

Implement a testbench for the `bin2bcd` entity in [bin2bcd_tb.vhd](tb/bin2bcd_tb.vhd).
The signals and the `uut` instance are already provided. Do **not** change this instance.

In contrast to your design, the testbench is pure software that never becomes a circuit.
Hence, there are **no restrictions** on the constructs you may use in the testbench.
Compute the expected outputs in the simplest way you can think of, i.e., using integers, `mod` and `/`.
Compare the length of this *reference model* with the length of your implementation!

**Requirements**:

- Your testbench must test **all** possible input values for the input width given by the generic `WIDTH`.
  Apply each input value for a non-zero amount of time (e.g., `wait for 10 ns;`) before checking the output.
- Your testbench must work for **any** `WIDTH` up to 12 bits. Do not hard-code a particular width anywhere in your testbench.
  You can run your testbench for a particular width, e.g., via `make gsim GENERICS="WIDTH=4"`.
- Report every mismatch with an assertion of severity `error`, and do not terminate the testbench early when you detect an error.
- Your testbench must not report any errors (or warnings) for a correct `bin2bcd`.
- Do not use your own `bin2bcd` (or any copy of its algorithm) to compute the expected values.

After the submission, we will test your design with our testbench, and your testbench with our correct converter as well as with a set of faulty converters, for various input widths.
Your testbench must pass for the correct converter and report at least one error for every faulty one.
Note that some bugs only show up for particular input widths.



## Deliverables

- **Implement**: [`bin2bcd.vhd`](src/bin2bcd.vhd)

- **Implement**: [`bin2bcd_tb.vhd`](tb/bin2bcd_tb.vhd)


[Return to main page](../../README.md)
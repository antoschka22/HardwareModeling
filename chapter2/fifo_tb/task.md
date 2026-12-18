
# FIFO Testbench

**Points:** 2 `|` **Keywords**: fifo, generic testbench, directed testing, verification, clock generation

[[_TOC_]]

Implement a testbench for the generic `fifo`.



## Background

A FIFO (first-in, first-out) buffer is the hardware equivalent of a queue: A producer writes data words into the buffer via its write port, and a consumer reads them, in the order they were written, via its read port. This decouples the producer and consumer of data, allowing them to operate at different speeds and at different times. Naturally, the capacity of a hardware FIFO is limited.
In order to give the producer and consumer the necessary information to cope with this limited capacity, a FIFO reports its current state via status flags: whether it can accept more data (`full`), whether it can provide data (`empty`), and whether it holds at least half of its capacity (`half_full`).


Internally, a FIFO consists of a memory for the data words and two pointers, a read pointer and a write pointer. After a reset, both pointers reference the first cell of the memory. On a write, the data word is stored at the cell referenced by the write pointer, and the write pointer is advanced to the next cell; on a read, the data word at the cell referenced by the read pointer is returned, and the read pointer is advanced likewise. When a pointer is advanced past the last cell of the memory, it wraps around to the first one. From the difference between the two pointers, i.e., the number of data words currently buffered, the FIFO derives its status flags.




## Description

Your task is to implement a testbench, `fifo_tb`, that checks whether a given FIFO implementation is correct.
The unit under test is the `fifo`, whose entity declaration is shown below. Note that this `fifo` is essentially a copy of the `fifo_1c1r1w` from the provided `mem` package. Hence, start by carefully studying the FIFO's interface and, in particular, its timing behavior in the library's [package documentation](../../lib/mem/doc.md).


```vhdl
component fifo is
	generic (
		DEPTH      : positive;
		DATA_WIDTH : positive
	);
	port (
		clk       : in  std_ulogic;
		res_n     : in  std_ulogic;

		rd_data   : out std_ulogic_vector(DATA_WIDTH-1 downto 0);
		rd        : in  std_ulogic;
		empty     : out std_ulogic;

		half_full : out std_ulogic;

		wr_data   : in  std_ulogic_vector(DATA_WIDTH-1 downto 0);
		wr        : in  std_ulogic;
		full      : out std_ulogic
	);
end component;
```


The FIFO is configured via the generics `DEPTH` and `DATA_WIDTH`:
`DEPTH` specifies the number of data words the FIFO can store and must be a power of two, while `DATA_WIDTH` specifies the number of bits per data word.
The `half_full` flag is asserted whenever the FIFO holds at least `DEPTH/2` data words.


**We provide you with a copy** of the library's FIFO in [src/fifo.vhd](src/fifo.vhd), so you can inject errors into the UUT and test your implementation.




## Testbench

Implement the testbench `fifo_tb` in [fifo_tb.vhd](tb/fifo_tb.vhd). The signal declarations and the FIFO instance are already provided. Do **not** change the `uut` instance, and leave its generics connected to the corresponding generics of your testbench. Also, do not change any entity or architecture name.


Your testbench must be **generic**: it must work for arbitrary valid FIFO configurations, i.e., arbitrary (power of two) values of `DEPTH` and arbitrary values of `DATA_WIDTH`, without any modification.
Do not hard-code a particular configuration anywhere in your testbench; derive everything (e.g., `DEPTH/2`) from the generics.
To run your testbench with a particular set of generics, use the make framework's `GENERICS` variable like in

```bash
  make [g|v]sim GENERICS="DEPTH=4,DATA_WIDTH=16"
```

We will test your testbench with several generic values for both `DEPTH` and `DATA_WIDTH`.


**Transaction procedures**

Encapsulate the FIFO interface access in procedures:

- a procedure `fifo_write` that writes one data word into the FIFO, and
- a procedure `fifo_read` that reads one data word from the FIFO and provides it to the caller via an `out` parameter.

Use these procedures for all reads/writes from/to the UUT, such that your testbench reads as a sequence of abstract FIFO transactions.
The only exception are tests where you need to interface with the write and read interface simultaneously and hence cannot use the blocking procedures.
The provided testbench file already contains empty procedure declarations for you to implement.
There is no need to change their interfaces and we strictly advise against doing so.


**Directed tests**

Write directed tests that drive the FIFO into specific states, and **assert** that it behaves as specified. Which and how many data values you apply is up to you, as long as your testbench is able to detect *any* mismatch between the specified and the observed behavior, in particular regarding status flags (`full`, `empty`, `half_full`) and data mismatches. Think about which mistakes are likely and which stimuli (corner cases!) are needed to reveal them.

Make sure that your testbench does not violate the specified FIFO interface, i.e., writes to a full FIFO or reads from an empty one.


**Requirements**:

- Report every mismatch with an assertion of severity `error`.
  Do **not** use any other severity type for reporting detected errors, and do not terminate the testbench early when you detect an error.
- Your testbench must not report any errors (or warnings) for a correct FIFO.
- Do NOT instantiate the FIFO from the mem package. Use the provided copy of the FIFO from `src`. The provided testbench file already does this for you.


After the submission, we will simulate your testbench with several correct FIFOs and a set of faulty FIFOs, each violating the specification. Your testbench must pass for all correct FIFOs and report at least one error for every faulty one. Note that some faults only show up for particular FIFO configurations.



## Deliverables

- **Implement**: [`fifo_tb.vhd`](tb/fifo_tb.vhd)


[Return to main page](../../README.md)
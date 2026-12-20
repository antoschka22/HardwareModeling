
# Block RAM

**Points:** 2 `|` **Keywords**: files, synthesis, inferred functions

[[_TOC_]]

Your task is to implement a **synchronous** random access memory block with write-through bypass logic and test it both in simulation and in hardware.



## Description

Implement a **synchronous** memory block with the following interface:


```vhdl
entity simple_dp_ram is
	generic (
		ADDR_WIDTH : positive := 8;
		DATA_WIDTH : positive := 32
	);
	port (
		clk   : in std_ulogic;
		res_n : in std_ulogic;

		rd_addr : in std_ulogic_vector(ADDR_WIDTH - 1 downto 0);
		rd_data : out std_ulogic_vector(DATA_WIDTH - 1 downto 0);

		wr_en   : in std_ulogic;
		wr_addr : in std_ulogic_vector(ADDR_WIDTH - 1 downto 0);
		wr_data : in std_ulogic_vector(DATA_WIDTH - 1 downto 0)
	);
end entity;
```


Implement a dual-port RAM (with a single read and a single write port) with `2**ADDR_WIDTH` entries with a width of `DATA_WIDTH` bits in the architecture `arch` of [`simple_dp_ram.vhd`](src/simple_dp_ram.vhd).
Whenever `wr_en` is set to `'1'` during a rising clock edge, the data applied at `wr_data` is written to the memory entry at address `wr_addr`.
Furthermore, in **each cycle** the RAM reads the data entry at address `rd_addr` and provides it at `rd_data` such that it is available immediately.
The only exception to this is the entry at address 0, which must always return the value 0 when being read.
Although it might seem like it, this is not a completely artificial exception.
For example, register files of processors can indeed have such a constraint to implement the *zero register* (which is always guaranteed to return the value 0 on a read).


The RAM shall feature a "write-through" bypass logic.
The purpose of this write-through bypass logic is to make the RAM output the data applied at `wr_data` at `rd_data` immediately (i.e., in the same clock cycle) if the read and write addresses (`[rd|wr]_addr`) are the same and a write is performed (`wr_en='1'`).
Note that this means that there must exist some combinational bypass logic.


Note that you must implement the RAM directly in VHDL, i.e., without instantiating available memory modules or IP cores.
Instead, use *memory inference*, i.e., write the code such that the tools can automatically infer that you want to use a memory.
To do so, please refer to Section 2.4.1 of the [Recommended Design Practices in the Altera Quartus Prime User Guide](https://docs.altera.com/r/docs/683323/18.1/quartus-prime-standard-edition-user-guide-design-recommendations/recommended-design-practices) to learn about inferring RAM functions from HDL code.
In particular, you shall implement a *single-clock synchronous RAM with new data read-during-write behavior*.


**IMPORTANT: For now ignore the reset signal (`res_n`), i.e., do not reset the memory!**




## Testbench

Create a testbench for the `simple_dp_ram` entity in [`simple_dp_ram_tb.vhd`](tb/simple_dp_ram_tb.vhd).

In your testbench create a clock generation process and connect all required signals to the UUT, setting the generics to `ADDR_WIDTH = 8` and `DATA_WIDTH = 8`.


Your testbench shall then read the provided [`debugdata_in.txt`](tb/debugdata_in.txt) file line-by-line, where each line contains an address (decimal), as well as 8 bits of binary data in the format `ADDRESS: BINARY_DATA`.
Note that in the testcases we provide, the input file is directly available as [`debugdata_in.txt`](tb/debugdata_in.txt) next to your testbench.

Extract the decimal address and the 8-bit binary data line-by-line and write the data to the given address in your `simple_dp_ram`.

Afterwards, loop over all possible address values and read the respective data from your RAM.
Write the read data if and only if there is valid data at that address (e.g., no 'U' or 'X' vectors) to a file called `debugdata_out.txt`.
Make sure to also format it as the input file: `ADDRESS: BINARY_DATA`.


You can use the dedicated `check` testcase to test whether your testbench correctly reads the input sequentially and whether your memory implementation is working correctly.
Run the testcase via `make check_gsim` or `make check_vsim`.
When everything is working properly, the command results in an output with something like:

```
$ make check_gsim
[...]
check passed!
```




## Hardware Test

Add an instance of the `simple_dp_ram` entity to the top-level architecture in [`top_arch.vhd`](top_arch.vhd) and make the following connections and configurations:

- Set `ADDR_WIDTH` to 4
- Set `DATA_WIDTH` to 4
- Connect the top-level `clk` signal to the `clk` input
- Connect `keys(0)` to `res_n` (right-most button)
- Connect `switches(3 downto 0)` to `rd_addr` and to `hex0`
- Connect `switches(7 downto 4)` to `wr_addr` and to `hex1`
- Connect `switches(11 downto 8)` to `wr_data` and to `hex2`
- Connect `not keys(3)` to `wr_en` (the keys are active-low, but `wr_en` is not!)
- Display `rd_data` using `hex3`

Use the `to_segs` function provided in the [`ssd_pkg`](../../lib/ssd/doc.md) to connect the respective signals to the seven-segment displays (`hex0-3`).


Next, synthesize the design with Quartus (`make qcompile`) and download it to the FPGA (`make qdownload`).
Check if the `simple_dp_ram` is able to store words and to read previously stored ones repeatedly via the connected peripherals.

Make sure that Quartus successfully inferred a RAM block and that the design is, hence, synthesized correctly (box denoted with `SYNC_RAM`).
To do so, open Quartus' RTL viewer (you can start the Quartus GUI via `make qgui`) and search for your entity, revealing its internals by clicking on it.
Make a screenshot of your entity while expanded, such that the RAM blocks are visible, and place it in the file screenshot_1.png.


Note that due to the small size of the RAM (a mere 64 bits) Quartus will detect the RAM and show it in the RTL viewer, but not use it in the final design (in case you are curious: in the post-layout viewer you will still find FFs being deployed).
This is due to the fact that the RAM blocks of our Cyclone FPGA have a size of 9 kbit and hence Quartus (usually rightfully) refuses to use so many bits to implement a RAM with a total size of 64 bits.
This is expected and fine for the task.




### Simple dual-port RAM with Reset

Finally, implement an additional architecture `beh_reset` for your `simple_dp_ram` entity in [`simple_dp_ram.vhd`](src/simple_dp_ram.vhd) and add reset functionality.
The asynchronous, active-low reset `res_n` should assign 0 to all RAM locations when active.
Then, instantiate both `simple_dp_ram` architectures inside your top-level architecture and assign the same input signals to the two RAMs, but display the `rd_data` of the second `simple_dp_ram` on `hex4`.


Next, let Quartus compile the design and open the RTL viewer again.
Then, study the difference between the two `simple_dp_ram` instances.
Make a screenshot of the `simple_dp_ram` with reset such that you can clearly see the difference between your `simple_dp_ram` with and without reset and provide it as screenshot_2.png.



## Deliverables

- **Create**: screenshot_1.png

- **Create**: screenshot_2.png

- **Implement**: [`simple_dp_ram.vhd`](src/simple_dp_ram.vhd)

- **Implement**: [`simple_dp_ram_tb.vhd`](tb/simple_dp_ram_tb.vhd)

- **Implement**: [`top_arch.vhd`](top_arch.vhd)


[Return to main page](../../README.md)
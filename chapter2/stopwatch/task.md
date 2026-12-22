
# Stopwatch

**Points:** 2 `|` **Keywords**: synchronous design, edge detection, synthesis

[[_TOC_]]

In this task you will implement a stopwatch that is controlled by the board's buttons and shows the elapsed seconds on the seven-segment displays.



## Task

Implement the `stopwatch`, i.e., write an architecture for the `stopwatch` entity in [`src/stopwatch.vhd`](src/stopwatch.vhd), having the following interface:


```vhdl
entity stopwatch is
	generic (
		CLK_PERIOD : time;
		DIGITS     : positive
	);
	port (
		clk     : in std_ulogic;
		res_n   : in std_ulogic;
		start_n : in std_ulogic;
		stop_n  : in std_ulogic;
		seconds : out unsigned(4*DIGITS-1 downto 0)
	);
end entity;
```


`clk` is the design's clock signal with period `CLK_PERIOD`, and `res_n` is an asynchronous, active-low reset signal.
The inputs `start_n` and `stop_n` are used to control the stopwatch and assumed to be **active-low**, debounced, and **uncorrelated** to `clk`.
The stopwatch outputs the seconds it counted at `seconds` and `DIGITS` is the number of available hexadecimal digits for displaying this time.

After the reset, the stopwatch is *cleared*: it outputs zero seconds and does not count.
Its behavior is then defined as follows:

| State | Press of `start_n` | Press of `stop_n` |
|---|---|---|
| Cleared | Start counting from zero | No effect |
| Running | No effect | Pause |
| Paused | Resume counting | Clear (`seconds` becomes zero) |

While the stopwatch is running, `seconds` is incremented by one **exactly** every `1 sec / CLK_PERIOD` clock cycles (assume that `1 sec` is an integer multiple of `CLK_PERIOD`).
When it is paused, it keeps its value, including the time already counted within the current second.
I.e., if counting stops at the internal counting value corresponding to 38.870 seconds, only .130 seconds pass after resuming until `seconds` becomes 39.
When it is cleared, the time counted within the current second is cleared as well, i.e., after the next start, a full second passes until `seconds` becomes 1.

Note that `seconds` shall **not** overflow, but stop at the highest value that can be displayed with `DIGITS` hexadecimal digits (i.e., `16**DIGITS - 1`).

A *press* of a button is the transition from `'1'` (released) to `'0'` (pressed), i.e., you need to detect the appropriate edge of the respective (synchronized) input signal.
How long a button is held afterwards must not make any difference.
Since the buttons are not synchronized to `clk`, synchronize `start_n` and `stop_n` using the `sync` core of the [library](../lib).
Use two synchronizer stages and think about a suitable reset value.
In the following, we refer to the outputs of these synchronizers as `start_n_sync` and `stop_n_sync`.

The timing of your stopwatch must **exactly** match the following rules (it is tested cycle-accurately):

  - A press of `start_n` is *detected* at a rising edge of `clk` at which `start_n_sync` is `'0'`, while it was `'1'` at the previous rising edge (likewise for `stop_n`).
    Due to the synchronizer, this is the case three rising edges after the first rising edge at which `start_n` is `'0'`.
  - A detected press takes effect at the rising edge at which it is detected (e.g., `seconds` becomes zero at this edge when the stopwatch is cleared).
  - The stopwatch uses an internal counter that advances at every rising edge at which the stopwatch was running *before* this edge (and `seconds` has not reached its maximum).
    I.e., after a start, the counter advances for the first time at the edge after the one at which the start was detected.
    After a stop, it advances for the last time at the edge at which the stop was detected.
  - Every `1 sec / CLK_PERIOD`-th advance of the counter increments `seconds` (and the counter starts over).
  - If a press of `start_n` and a press of `stop_n` are detected at the same edge, the press of `stop_n` is ignored.

The following timing diagram illustrates this for a start of the stopwatch with `N = 1 sec / CLK_PERIOD = 4`.
If `start_n` is `'0'` for the first time at rising edge $k$, `seconds` becomes 1 at rising edge $k + 3 + N$.
Note that `start_n_sync`, `press detected`, `running` and `cnt` (the internal counter) are internal signals of our reference implementation, which you do not need to replicate.


![Starting the Stopwatch (N = 4)](.mdata/start_timing.svg)



## Testbench

Write a **self-checking** testbench for your `stopwatch` in [`tb/stopwatch_tb.vhd`](tb/stopwatch_tb.vhd), using assertions of severity `error` and sensible reports.
Run it with the `stopwatch_{gsim,vsim}[_gui]` targets.

Your testbench must check all aspects of the specification above, including the exact timing of the increments, pausing and resuming within a second, clearing, and automatic stop at the maximum value.
Choose `CLK_PERIOD` and `DIGITS` such that the simulation does not take forever (e.g., the provided `CLK_PERIOD` of `1 ms`, which results in 1000 clock cycles per second) and make sure the simulation terminates within 10 000 000 clock cycles.

Checking exact clock cycles quickly becomes messy if you write your stimulus process as a long list of signal assignments and `wait` statements.
Instead, we recommend a testbench operating on a level of transacations.
I.e., first write a few procedures (declared in your stimulus process) for the recurring actions and checks, then describe each test scenario as a short sequence of calls to them.
Useful procedures could, for instance, be:

  - Advancing the clock by one or more cycles while counting the elapsed rising edges, so that every point in time has a cycle number you can compute with.
  - Pressing a button for a given number of cycles, returning the cycle number of the first rising edge that sees the press.
  - Expecting a stable value, i.e., checking that `seconds` keeps a given value for a given number of cycles (e.g., while the stopwatch is paused or saturated).
  - Expecting an increment at an exact cycle relative to a reference cycle (e.g., the cycle of a button press or of the previous increment), returning the cycle at which it happened.
  - Resetting** the stopwatch.

Some further hints:

  - Change inputs at the falling clock edges and sample outputs at the falling edges as well; this way, you won't have race conditions between the sampling of values at rising clock edges, and the application of stimuli.
  - Derive all expected cycle counts from `CLK_PERIOD` and the synchronizer delay instead of hard-coding numbers, so your testbench still works when you change `CLK_PERIOD` or `DIGITS`.

We will run your testbench against a correct reference implementation of the stopwatch, as well as against several faulty stopwatches.
In order for the testing to work, do **not** change the `uut : stopwatch` component instantiation.




## Synthesis and Hardware Test

The final goal of this task is to run your design on the board.
To achieve this, instantiate your `stopwatch` in [`top_arch.vhd`](top_arch.vhd) with `DIGITS = 4`.
Use `keys(0)` as active-low reset, `keys(1)` for `start_n` and `keys(2)` for `stop_n`.
Show `seconds` on `ledr`, as well as on the four right-most seven-segment displays (`hex0-3`) as a hexadecimal number, using the `to_segs` function of the `ssd_pkg` (one display per 4-bit hexadecimal digit).
The other seven-segment displays shall be turned off (`SSD_CHAR_OFF` constant).

On some boards the buttons are already quite worn from the frequent use over the past years.
In case a button does not appear to work, feel free to map it to `keys(3)`.
We will only synthesize your top design and not test its functional behavior (which is essentially just the independently tested `stopwatch` anyway).

Use the regular 50 MHz board clock, `clk`, and make sure the `CLK_PERIOD` constant in [`top_arch.vhd`](top_arch.vhd) matches it.
Synthesize your design and test it on the board.
Your submission is compiled with Quartus as part of the tests: it must compile without errors, must not contain latches, and must meet the timing requirements.



## Deliverables

- **Implement**: [`stopwatch.vhd`](src/stopwatch.vhd)

- **Implement**: [`stopwatch_tb.vhd`](tb/stopwatch_tb.vhd)

- **Implement**: [`top_arch.vhd`](top_arch.vhd)


[Return to main page](../../README.md)
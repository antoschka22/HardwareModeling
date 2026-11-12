
# Creative Challenge

**Points:** 1 `|` **Keywords**: vhdldraw, control flow

[[_TOC_]]

In this exercise the only limit is your imagination!
You already used CodeDraw to draw things on screen in EP1 - now do the same in VHDL.
You can draw whatever you want in this task using VHDLDraw: abstract art, a logo, a game or movie character, a mandala, the skyline of a city --- anything you can think of.
This task is your sandbox to get started with VHDL's syntax without thinking about hardware yet.



## Description

Use your drawing as an opportunity to try out the control-flow and structuring constructs of VHDL.
Hence, your drawing program, implemented in [creative.vhd](src/creative.vhd), must use each of the following at least once:

- a process and a variable (the existing process is fine, the `draw` variable does not count)
- a `for` loop and a `while` loop
- two distinct kinds of conditional statements (`if` / `case` --- an `if`'s branches do not count as two)
- a procedure **and** a function

How you use these constructs is entirely up to you.
For example, drawing in a grid might match well with a `for` loop, filling an area with a certain pattern with a `while` loop.
Symmetry and repeatedly drawing the same structure lends itself to a subprogram.

Once you are done, you can view your creation by using `ffplay creative.ppm` (unless you changed the name of the dumped file).




### Examples

To spark your imagination, you can inspire yourself at some of the images drawn by students last year:


![Examples from the previous year](.mdata/examples.png)

## Deliverables

- **Implement**: [`creative.vhd`](src/creative.vhd)


[Return to main page](../../README.md)
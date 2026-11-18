
# Optical Illusions

**Points:** 1 `|` **Keywords**: control flow, math_real, vhdldraw

[[_TOC_]]

Your task is to use [VHDLDraw](../../lib/vhdldraw/doc.md) to draw optical illusions.
The purpose of this is to allow you to get familiar with the control flow structures and types in VHDL.



## Description

Implement the two optical illusions below.
There are no restrictions on how to implement them, but in the spirit of practicing we recommend using subprograms for repeated structures / computations, as well as variables and constants in addition to the loops and conditionals you will need anyway.




### Ouchi

- Implement the *Ouchi* illusion shown below in [ouchi.vhd](src/ouchi.vhd).
- The window is a square with a length of `800px`.
- The horizontal black and white rectangles have a width of `32px` and a height of `8px`.
- The left-most horizontal rectangle has the color black and the horizontal rectangles alternate their colors between both columns *and* rows.
- The rectangle at the figure's center has a width of `200px` and a height of `224px`.
- The vertical rectangles at the center have a width of `8px` and a height of `32px`.
- The left-most vertical rectangle has black and the rectangle color alternates between both columns *and* rows.


![ouchi](.mdata/ouchi.png)


### Concentric

- Implement the concentric ring illusion shown below in [concentric.vhd](src/concentric.vhd).
- The window shall have a width of `840px` and a height of `480px`.
- The illusion consists of concentric circles in a grid of four rows and seven columns.
- At each grid node there are six concentric rings, with the biggest one having a radius of `60px`.
With each circle the radius decreases by 10 pixels.
- Each circle has a different shade of gray.
Start with the value 220 for all three color channels for the outer-most ring and then decrement this value by 40 for each ring.
- In addition to that, you should draw a black outline for each circle with a line width of `1px`
- At each grid node also draw a black diamond. As width and height for the diamonds use the diameter of the biggest concentric circle. The line width of the diamonds should be `2px`.


![concentric](.mdata/concentric.png)


## Testing

To draw the optical illusions you can run `make {concentric | ouchi}_{vsim | gsim}`.
The artifacts created by the simulations are in `sim/ghdl/ILLUSION/ILLUSION.ppm` where `ILLUSION={concentric | ouchi}`.



## Deliverables

- **Implement**: [`concentric.vhd`](src/concentric.vhd)

- **Implement**: [`ouchi.vhd`](src/ouchi.vhd)


[Return to main page](../../README.md)
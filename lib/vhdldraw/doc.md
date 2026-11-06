
# VHDLDraw Package
The `vhdldraw_pkg` allows you to draw to frames using a similar interface as provided by EP1's CodeDraw.


[[_TOC_]]

## Lib Core Structure
- [`Makefile`](Makefile)
- [`inc.mk`](inc.mk)
- **src/**
  - [`vhdldraw_pkg.vhd`](src/vhdldraw_pkg.vhd)
- **tb/**
  - [`example.vhd`](tb/example.vhd)


## Overview

`VHDLDraw` is based on the protected type `vhdldraw_t`.
While we will only cover protected types in a future lecture of this course, it completely suffices for now if you think about such a type being a class as in an object-oriented language such as Java.


We try to make VHDLDraw adhere to the interface you know from EP1's CodeDraw as much as possible (within the limits imposed by using VHDL).
However, VHDLDraw also only supports a subset of CodeDraw's functionality because we
1. won't use VHDLDraw too much in the future tasks and thus restrict ourselves to a useful and easy to implement subset
2. cannot create an equivalent implementation in VHDL due to its different focus as e.g. Java

You will find a short "How-To" to get you started at the bottom of this documentation.



## Types and Constants
-   ```vhdl
    type color_t is record
    	red   : unsigned(7 downto 0);
    	green : unsigned(7 downto 0);
    	blue  : unsigned(7 downto 0);
    end record;
    ```
    
    This type is used to hold information about the pen and pixel colors.
    It uses the RGB system to define a color and therefore consists of three elements, `r`ed, `g`reen and `b`lue.
    Each color component has a range of 8 bits (0 to 255).
    You might find the `create_color` function useful.
    
    
---


-   ```vhdl
    constant BLACK    : color_t := (others => (others => '0'));
    constant WHITE    : color_t := (others => (others => '1'));
    constant RED      : color_t := (red => x"FF", green => x"00", blue => x"00");
    constant GREEN    : color_t := (red => x"00", green => x"FF", blue => x"00");
    constant BLUE     : color_t := (red => x"00", green => x"00", blue => x"FF");
    constant CYAN     : color_t := (red => x"00", green => x"FF", blue => x"FF");
    constant YELLOW   : color_t := (red => x"FF", green => x"FF", blue => x"00");
    constant MAGENTA  : color_t := (red => x"FF", green => x"00", blue => x"FF");
    constant PURPLE   : color_t := (red => x"66", green => x"00", blue => x"CC");
    constant ORANGE   : color_t := (red => x"FF", green => x"80", blue => x"00");
    constant PINK     : color_t := (red => x"FF", green => x"AA", blue => x"AA");
    constant GRAY     : color_t := (red => x"80", green => x"80", blue => x"80");
    constant BROWN    : color_t := (red => x"80", green => x"40", blue => x"00");
    ```
    
    Predefined constants for some of the most commonly used colors.
    
    
---


-   ```vhdl
    type points_t is array(natural range <>) of integer;
    ```
    
    Auxiliary type for the polygon subporgrams. Refer to the documentation of `drawPolyon` for an example usage of this type.
    
    




## Subprograms
-   ```vhdl
    function from_rgb332(r, g, b : natural) return color_t;
    ```
    
    This function can be used to create new colors. Note that the three RGB color components, `r`, `g` and `b` must be within the respective range given in `color_t`.
    
    
---


-   ```vhdl
    function from_rgb332(r, g, b : natural) return color_t;
    ```
    
    This function can be used to convert colors created in the legacy RGB 3-3-2 color format to 24-Bit RGB colors (used now).
    
    
---


-   ```vhdl
    procedure init(width : natural; height: natural);
    ```
    
    Initializes the frame of a `vhdldraw_t` variable to `width` times `height` pixels.
    Repeated calls of this subprogram remove the previous frame (**including all its content**) and replace it by a respective new one.
    Note that the frame will initially be filled with white pixels.
    
    
---


-   ```vhdl
    procedure init(size : natural);
    ```
    
    Overload of the `init` subprogram for quadtratic frames.
    
---


-   ```vhdl
    impure function getWidth return natural;
    ```
    
    
    
---


-   ```vhdl
    impure function getHeight return natural;
    ```
    
    Returns the frame's width / height in pixels.
    
---


-   ```vhdl
    procedure setColor(color : color_t);
    procedure setColor(r, g, b : natural);
    ```
    
    Sets the pen color with which the drawing subprograms draw to the frame. All calls to a subprogram that draws to the frame after a `setColor` will use the respective color.
    The initial pen color is black.
    Either accepts a color given as `color_t` value, or as triple of `r`ed, `g`reen and `b`lue values.
    Be aware the limitations of the possible colors (as stated at the respective entry of this document) though.
    
    
---


-   ```vhdl
    impure function getColor return color_t;
    ```
    
    Returns the current pen color.
    
    
---


-   ```vhdl
    procedure setLineWidth(lineWidth : natural);
    ```
    
    Sets the line width of the pen in pixels. The default value is 1 px.
    The line width is used for the draw functions drawing shape outlines online (those starting with the prefix `draw` rather than `fill`).
    
    
---


-   ```vhdl
    impure function getLineWidth return natural;
    ```
    
    Returns the current line width in pixels.
    
    
---


-   ```vhdl
    procedure clear(color : color_t := WHITE);
    ```
    
    Fills the **whole** frame with the given color (if none given white).
    
    
---


-   ```vhdl
    procedure show(filename : string);
    ```
    
    Exports the current frame as [.ppm](https://de.wikipedia.org/wiki/Portable_Anymap) file with name `filename`.
    The file will be stored in the directory where the simulation is run.
    
    
---


-   ```vhdl
    procedure drawPoint(x, y : integer);
    ```
    
    Sets the pixel at the coordinates `x`, `y` to the current drawing color.
    
    
---


-   ```vhdl
    procedure drawLine(x0, y0, x1, y1 : integer);
    ```
    
    Draw a line from the coordinates (`x0`,`y0`) to (`x1`,`y1`).
    
    
---


-   ```vhdl
    procedure drawSquare(x, y : integer; size : integer);
    procedure fillSquare(x, y : integer; size : integer);
    ```
    
    Draws / fills the outline of a square with a size of `size`.
    The coordinates (`x`,`y`) define the top left corner of the square.
    
    
---


-   ```vhdl
    procedure drawRectangle(x, y : integer; width, height : integer);
    procedure fillRectangle(x, y : integer; width, height : integer);
    ```
    
    Draws / fills the oultine of a rectangle `width` pixels wide and `height` pixels high.
    The coordinates (`x`,`y`) define the top left corner of the rectangle.
    
    
---


-   ```vhdl
    procedure drawCircle(centerX, centerY : integer; radius : natural);
    procedure fillCircle(x, y : integer; radius : natural);
    ```
    
    Draws / fills the outline of a circle with a radius of `radius`.
    (`centerX`,`centerY`) defines the center point of the circle.
    
    
---


-   ```vhdl
    procedure drawEllipse(centerX, centerY :integer; horizontalRadius, verticalRadius : natural);
    procedure fillEllipse(x, y : integer; horizontalRadius, verticalRadius : natural);
    ```
    
    Draws / fills the outline of an ellipse with a major axis of `horizontalRadius` and a minor axis of `verticalRadius`.
    (`centerX`,`centerY`) defines the center point of the ellipse.
    
    
---


-   ```vhdl
    procedure drawTriangle(x0, y0, x1, y1, x2, y2 : integer);
    procedure fillTriangle(x0, y0, x1, y1, x2, y2 : integer);
    ```
    
    Draws / fills the outline of a triangle connecting the three coordinate pairs `(x0,y0)`, `(x1,y1)` and `(x2,y2)`.
    
    
---


-   ```vhdl
    procedure drawPolygon(vertices : points_t);
    procedure fillPolygon(vertices : points_t);
    ```
    
    Draws / fills the outline of a polygon connecting a given list of coordinates pairs (the list must hence always have an even length!).
    As in CodeDraw, the list is given as `x0, y0, x1, y1, x2, ...` etc..
    Note that `points_t` is an array type.
    Hence, if you want to pass the coordinate pairs of a polyon as literals, you need to wrap the list in parentheses.
    For example, drawing a triangle using `drawPolygon` would look like `drawPolygon((x0,y0, x1,y1, x2,y2));`.
    
    





## How-To

To use VHDLDraw, you need to create an instance of it.
Do this by creating a `variable` of the `vhdldraw_t` type within the declarative part of a process.
You then need to initialize the frame of this variable using the `init` subprogram.
This frame has its origin at the top left corner with coordinates (0,0).
The bottom right corner is at the coordinates (`width`,`height`) where `width` and `height` are the frame's width respectively height in pixels.
As in CodeDraw, drawing outside the frame has no effect, i.e., drawing at e.g., `width+1`,`height+1` will simply do nothing (it will also not produce an error or a warning - just as in CodeDraw).

As with objecst in OOP languages, you can call a subprogram of a protected type in VHDL by refering to the instance identifier and then calling the subprograms.
For example, when initializing the frame size of a `vhdldraw_t` variable called `draw` use `draw.init(...);`.
You can find the documentation of `init` and the other subprograms of `vhdldraw_t` below.
**Important**: As with CodeDraw, VHDLDraw requires you to call its `show` subprogram once you want to display the frame you drawed to.
However, as VHDL is not really equipped to display frame we instead export the frame data to an image file (`.ppm` extension).
You can view this image using e.g. `ffplay IMGNAME.ppm`.




[Return to main page](../../README.md)
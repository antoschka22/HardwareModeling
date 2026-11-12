use work.vhdldraw_pkg.all;

entity creative is
end entity;

architecture arch of creative is

    -- Returns a horizontal X-offset to make the worm's body curve
    function get_worm_curve(segment : integer) return integer is
        variable offset : integer := 0;
    begin
        case segment is
            when 0      => offset := -35; -- Base of the worm (bottom)
            when 1      => offset := -25;
            when 2      => offset := -10;
            when 3      => offset := 5;
            when 4      => offset := 20;
            when 5      => offset := 30;
            when 6      => offset := 25;
            when 7      => offset := 15;
            when others => offset := 0;   -- Top head position (mandatory catch-all)
        end case;
        return offset;
    end function get_worm_curve;

    -- Draws the open mouth of the sandworm with baleen teeth
    procedure draw_worm_mouth(
        variable draw : inout vhdldraw_t; -- to modify the canvas
        center_x      : in integer;
        center_y      : in integer;
        radius        : in natural
    ) is
    begin
        -- Outer thick skin rim
        draw.setColor(110, 75, 50);
        draw.fillCircle(center_x, center_y, radius);

        -- Inner dark throat
        draw.setColor(25, 10, 10);
        draw.fillCircle(center_x, center_y, radius - 12);

        -- Crystalline teeth radiating from the center
        draw.setColor(240, 230, 200); -- Bone white
        draw.drawLine(center_x - 35, center_y, center_x + 35, center_y); -- Horizontal
        draw.drawLine(center_x, center_y - 35, center_x, center_y + 35); -- Vertical
        draw.drawLine(center_x - 25, center_y - 25, center_x + 25, center_y + 25); -- Diagonal 1
        draw.drawLine(center_x - 25, center_y + 25, center_x + 25, center_y - 25); -- Diagonal 2

        -- Deepest center gullet (covers the middle of the lines so teeth stick out)
        draw.setColor(10, 5, 5);
        draw.fillCircle(center_x, center_y, 18);
    end procedure draw_worm_mouth;

begin

    main : process is
        variable draw : vhdldraw_t;

        variable green_val : integer := 0;
        variable seg_idx   : integer := 0;
        variable worm_x    : integer := 200;
        variable worm_y    : integer := 310;
    begin
		-- change the dimensions to anything you want
        draw.init(400, 400);

		-- Arrakis desert sky gradient
        for y in 0 to 399 loop
            -- Transitions from dusty red-orange at the top to bright gold at the horizon
            green_val := 70 + (y * 130) / 400;
            draw.setColor(235, green_val, 50);
            draw.drawLine(0, y, 399, y);
        end loop;

        -- the two moons of arrakis
        draw.setColor(255, 240, 200);
        draw.fillCircle(80, 80, 28);
        draw.fillCircle(135, 115, 14);

        -- Shai hulud
        while seg_idx <= 8 loop
            -- curve worm from left and right
            worm_x := 200 + get_worm_curve(seg_idx);

            if (seg_idx mod 2 = 0) then
                draw.setColor(125, 85, 55); -- Lighter leathery ring
            else
                draw.setColor(90, 60, 40);  -- Darker shadow ring
            end if;

            draw.fillCircle(worm_x, worm_y, 55);

            -- Move up for the next body segment
            worm_y  := worm_y - 18;
            seg_idx := seg_idx + 1;
        end loop;

        -- Mouth
        -- Call our procedure at the final top position of the worm
        draw_worm_mouth(draw, worm_x, worm_y + 18, 55);

        -- Foreground 
        draw.setColor(215, 145, 55); -- Back dune (darker gold)
        draw.fillCircle(100, 520, 240);

        draw.setColor(235, 170, 75); -- Front dune (brighter sand)
        draw.fillCircle(310, 540, 250);

        draw.show("creative.ppm");
        wait;
    end process;

-- You can (but do not have to) use this check-list to keep track of your code constructs
-- Make sure to use at least
-- [x] one process (the one above)
-- [X] one variable (other than `draw`)
-- [X] one for loop
-- [X] one while loop
-- [X] two distinct conditional statements
-- [X] one function
-- [X] one procedure
end architecture;
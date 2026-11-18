use work.vhdldraw_pkg.all;

entity concentric is
end entity;

architecture arch of concentric is
begin
	process is
		constant width : natural := 840;
		constant height : natural := 480;
		variable vhdldraw : vhdldraw_t;

		-- you might want to add some auxiliary subprograms or constants / variables in here
		constant rows : natural := 4;
        constant cols : natural := 7;
        constant max_radius : natural := 60;
        constant diameter : natural := 120; -- 2 * max_radius

        variable center_x : integer := 0;
        variable center_y : integer := 0;

		-- helper procedure to draw the 6 concentric circles at (cx, cy)
        procedure draw_circles(cx : integer; cy : integer) is
            variable radius : natural;
            variable gray : natural;
        begin
            -- 6 concentric circles from outside (i=0) to inside (i=5)
            vhdldraw.setLineWidth(1);
            for i in 0 to 5 loop
                radius := max_radius - (i * 10);
                gray := 220 - (i * 40);

                -- circle with gray shade
                vhdldraw.setColor(gray, gray, gray);
                vhdldraw.fillCircle(cx, cy, radius);

                -- 1px black outline
                vhdldraw.setColor(BLACK);
                vhdldraw.drawCircle(cx, cy, radius);
            end loop;
        end procedure;

        -- helper procedure to draw the diamond at (cx, cy)
        procedure draw_diamond(cx : integer; cy : integer) is
        begin
            vhdldraw.setColor(BLACK);
            vhdldraw.setLineWidth(2);
            vhdldraw.drawPolygon((
                cx, cy - max_radius,  -- top point
                cx + max_radius, cy,  -- right point
                cx, cy + max_radius,  -- bottom point
                cx - max_radius, cy   -- left point
            ));
        end procedure;

	begin
		vhdldraw.init(width, height);

		-- loop through all 4 rows and 7 columns
        for row in 0 to rows - 1 loop
            for col in 0 to cols - 1 loop
                center_x := (col * diameter) + max_radius;
                center_y := (row * diameter) + max_radius;

                draw_circles(center_x, center_y);
                draw_diamond(center_x, center_y);
            end loop;
        end loop;

        vhdldraw.show("concentric.ppm");
        wait;
	end process;

end architecture;

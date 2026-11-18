use work.vhdldraw_pkg.all;

entity ouchi is
end entity;

architecture arch of ouchi is
begin
	process is
		constant window_size : natural := 800;
		constant width : natural := 32;
		constant height : natural := 8;
		variable vhdldraw : vhdldraw_t;

		-- you might want to add some auxiliary subprograms or constants / variables in here
		-- Constants for the center area
        constant center_width : natural := 200;
        constant center_height : natural := 224;
        constant start_x : natural := (window_size - center_width) / 2;  -- 300
        constant start_y : natural := (window_size - center_height) / 2; -- 288

		-- Variables for pixel coordinates
        variable x : integer := 0;
        variable y : integer := 0;
	begin
		vhdldraw.init(window_size);

		-- draw the illusion here
		-- draw background
        -- 800 / 8 = 100 rows (0 to 99), 800 / 32 = 25 columns (0 to 24)
        for row in 0 to (window_size / height) - 1 loop
            for col in 0 to (window_size / width) - 1 loop
                if (row + col) mod 2 = 0 then
                    vhdldraw.setColor(BLACK);
                else
                    vhdldraw.setColor(WHITE);
                end if;

                x := col * width;
                y := row * height;
                vhdldraw.fillRectangle(x, y, width, height);
            end loop;
        end loop;

        -- draw center illusion
        -- 224 / 32 = 7 rows (0 to 6), 200 / 8 = 25 columns (0 to 24)
        for row in 0 to (center_height / width) - 1 loop
            for col in 0 to (center_width / height) - 1 loop
                if (row + col) mod 2 = 0 then
                    vhdldraw.setColor(BLACK);
                else
                    vhdldraw.setColor(WHITE);
                end if;

                x := start_x + (col * height);
                y := start_y + (row * width);
                vhdldraw.fillRectangle(x, y, height, width);
            end loop;
        end loop;

		vhdldraw.show("ouchi.ppm");
		wait;
	end process;

end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.math_pkg.all;
use work.mem_pkg.all;

entity dp_ram_2c2rw_tb is
end entity;

architecture bench of dp_ram_2c2rw_tb is


	constant NUMBER_TESTS : integer := 100;

	constant ADDR_WIDTH : integer := 16;
	constant DATA_WIDTH : integer := 32;
	signal clk1  : std_ulogic;
	signal clk2  : std_ulogic;
	signal res_n : std_ulogic;

	signal rw1_addr    : std_ulogic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
	signal rw1_rd_data : std_ulogic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
	signal rw1_rd      : std_ulogic                                 := '0';
	signal rw1_wr_data : std_ulogic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
	signal rw1_wr      : std_ulogic                                 := '0';
	signal rw2_addr    : std_ulogic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
	signal rw2_rd_data : std_ulogic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
	signal rw2_rd      : std_ulogic                                 := '0';
	signal rw2_wr_data : std_ulogic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
	signal rw2_wr      : std_ulogic                                 := '0';

	constant CLK1_PERIOD      : time := 10 ns;
	constant CLK2_PERIOD      : time := 20 ns;
	constant CLK1_PHASE_SHIFT : time := 0 ns;
	constant CLK2_PHASE_SHIFT : time := 3 ns;
	signal stop_clock1 : boolean := false;
	signal stop_clock2 : boolean := false;
begin

	uut: entity work.dp_ram_2c2rw
		generic map (
			ADDR_WIDTH => ADDR_WIDTH,
			DATA_WIDTH => DATA_WIDTH
		)
		port map (
			clk1        => clk1,
			clk2        => clk2,
			rw1_addr    => rw1_addr,
			rw1_rd_data => rw1_rd_data,
			rw1_rd      => rw1_rd,
			rw1_wr_data => rw1_wr_data,
			rw1_wr      => rw1_wr,
			rw2_addr    => rw2_addr,
			rw2_rd_data => rw2_rd_data,
			rw2_rd      => rw2_rd,
			rw2_wr_data => rw2_wr_data,
			rw2_wr      => rw2_wr
		);

	stimulus_on_clk1: process
		procedure reset is
		begin
			res_n <= '0';
			rw1_addr <= (others => '0');
			rw1_rd <= '0';
			rw1_wr <= '0';

			wait until rising_edge(clk1);
			wait until rising_edge(clk1);
			wait until rising_edge(clk1);
			res_n <= '1';
		end procedure;
	begin
		report "starting simulation" severity note;

		reset;
		wait for 1 ns;

		-- Begin adding stimulus
		for i in 0 to NUMBER_TESTS - 1 loop
			-- Write to port 1
			rw1_addr <= std_logic_vector(to_unsigned(i, ADDR_WIDTH));
			rw1_wr_data <= std_logic_vector(to_unsigned(i * 10, DATA_WIDTH));
			rw1_wr <= '1';
			wait for CLK1_PERIOD;
			rw1_wr <= '0';
		end loop;

		for i in 0 to NUMBER_TESTS - 1 loop
			-- Read from port 1
			rw1_addr <= std_logic_vector(to_unsigned(i, ADDR_WIDTH));
			rw1_rd <= '1';
			wait for CLK1_PERIOD;
			rw1_rd <= '0';

			wait for CLK1_PERIOD;

			assert rw1_rd_data = std_logic_vector(to_unsigned(i * 10, DATA_WIDTH))
				report "Data mismatch on port 1 before wait at address " & integer'image(i)
				severity error;

			for j in 0 to 10 loop
				wait for CLK1_PERIOD;
			end loop;

			assert rw1_rd_data = std_logic_vector(to_unsigned(i * 10, DATA_WIDTH))
				report "Data mismatch on port 1 after wait at address " & integer'image(i)
				severity error;
		end loop;

		report "stimulus done on clk1" severity note;
		stop_clock1 <= true;
		wait;
	end process;

	stimulus_on_clk2: process
	begin
		-- reset signals
		rw2_addr <= (others => '0');
		rw2_rd <= '0';
		rw2_wr <= '0';

		wait until rising_edge(res_n);
		wait until rising_edge(clk2);
		wait for 1 ns;

		-- Begin adding stimulus
		for i in 0 to NUMBER_TESTS - 1 loop
			-- Write to port 1
			rw2_addr <= std_logic_vector(to_unsigned(128 + i, ADDR_WIDTH));
			rw2_wr_data <= std_logic_vector(to_unsigned(i * 10, DATA_WIDTH));
			rw2_wr <= '1';
			wait for CLK2_PERIOD;
			rw2_wr <= '0';
		end loop;

		for i in 0 to NUMBER_TESTS - 1 loop
			-- Read from port 1
			rw2_addr <= std_logic_vector(to_unsigned(128 + i, ADDR_WIDTH));
			rw2_rd <= '1';
			wait for CLK2_PERIOD;
			rw2_rd <= '0';

			wait for CLK2_PERIOD;
			assert rw2_rd_data = std_logic_vector(to_unsigned(i * 10, DATA_WIDTH))
				report "Data mismatch on port 2 before wait at address " & integer'image(128 + i)
				severity error;

			for j in 0 to 10 loop
				wait for CLK2_PERIOD;
			end loop;

			assert rw2_rd_data = std_logic_vector(to_unsigned(i * 10, DATA_WIDTH))
				report "Data mismatch on port 2 after wait at address " & integer'image(128 + i)
				severity error;
		end loop;

		report "stimulus done on clk2" severity note;
		stop_clock2 <= true;
		wait;
	end process;

	generate_clk1: process
	begin
		wait for CLK1_PHASE_SHIFT;
		while not stop_clock1 loop
			clk1 <= '0', '1' after CLK1_PERIOD / 2;
			wait for CLK1_PERIOD;
		end loop;
		wait;
	end process;

	generate_clk2: process
	begin
		wait for CLK2_PHASE_SHIFT;
		while not stop_clock2 loop
			clk2 <= '0', '1' after CLK2_PERIOD / 2;
			wait for CLK2_PERIOD;
		end loop;
		wait;
	end process;

end architecture;


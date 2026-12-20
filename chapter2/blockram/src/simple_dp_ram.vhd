library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- =============================================================================
-- simple_dp_ram: simple dual-port RAM = 1 read port + 1 write port, 1 clock.
--   * 2**ADDR_WIDTH entries, each DATA_WIDTH bits wide
--   * write: synchronous, on rising_edge(clk) when wr_en = '1'
--   * read : every cycle, from rd_addr
--   * address 0 always reads as 0          ("zero register", like RISC-V x0)
--   * write-through bypass: if wr_en = '1' and rd_addr = wr_addr, rd_data shows
--     wr_data in the SAME cycle (combinational path wr_data -> rd_data)
--
-- Generics make the RAM size configurable. The TB uses 8/8, the top level 4/4.
-- When you change the interface or add generics, update ALL instances
-- (tb + top_arch), otherwise elaboration fails.
-- =============================================================================
entity simple_dp_ram is
	generic (
		ADDR_WIDTH : positive := 8;
		DATA_WIDTH : positive := 32
	);
	port (
		clk   : in std_ulogic;
		res_n : in std_ulogic;  -- unused in "arch", used in "beh_reset"

		rd_addr : in std_ulogic_vector(ADDR_WIDTH - 1 downto 0);
		rd_data : out std_ulogic_vector(DATA_WIDTH - 1 downto 0);

		wr_en   : in std_ulogic;
		wr_addr : in std_ulogic_vector(ADDR_WIDTH - 1 downto 0);
		wr_data : in std_ulogic_vector(DATA_WIDTH - 1 downto 0)
	);
end entity;

-- Single-clock simple dual-port synchronous RAM with new data
-- read-during-write behavior (Quartus inference template: the read address
-- is registered, the memory array is read with the registered address).
-- On top of the RAM there is a combinational write-through bypass and the
-- address 0 "zero register" exception.
--
-- Block diagram:
--
--   wr_addr/wr_data/wr_en --> [ ram array ] --ram_rd_data--> +--------+
--   rd_addr --> [FF rd_addr_reg] --^                          | output |--> rd_data
--   rd_addr, wr_addr, wr_en, wr_data ------------------------>|  mux   |
--                                                             +--------+
--
-- TIMING:
--   The RAM part has 1 cycle latency: you apply rd_addr, then after the next
--   rising edge ram_rd_data holds ram(rd_addr). The zero check and the bypass
--   instead use the CURRENT (unregistered) rd_addr, so they act immediately.
--   In the TB, set inputs on the falling edge and sample on the next falling
--   edge, so exactly one rising edge happens in between.
architecture arch of simple_dp_ram is
	-- ram_t: an array of 2**ADDR_WIDTH words. Quartus recognises this
	-- pattern (array signal + synchronous write + registered read address)
	-- and infers a SYNC_RAM block, visible in the RTL viewer.
	subtype ram_entry_t is std_ulogic_vector(DATA_WIDTH - 1 downto 0);
	type ram_t is array(0 to 2**ADDR_WIDTH - 1) of ram_entry_t;

	-- No initial value on "ram". In simulation it starts as all 'U', which
	-- is how the TB knows which addresses were never written (is_X check).
	signal ram         : ram_t;
	signal rd_addr_reg : std_ulogic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
	signal ram_rd_data : ram_entry_t;
begin

	-- Memory (no reset, so Quartus can infer a block RAM).
	-- RULES for staying "inferable" when you add features:
	--   * do NOT reset the ram array (see beh_reset: it turns into FFs)
	--   * only ONE write per clock into the array (one write port)
	--   * do not read the array at two different addresses (that would need
	--     a second read port; Quartus may then duplicate the RAM or use FFs)
	--   * logic AROUND the RAM (bypass, muxes, counters) is fine
	sync : process(clk)
	begin
		if rising_edge(clk) then
			if wr_en = '1' then
				-- convert the slv address to an integer index
				ram(to_integer(unsigned(wr_addr))) <= wr_data;
			end if;
			-- register the read address -> synchronous read (template style)
			rd_addr_reg <= rd_addr;
		end if;
	end process;

	-- Read the array with the REGISTERED address (outside the clocked process,
	-- as the "new data" template does). This is the block RAM output.
	ram_rd_data <= ram(to_integer(unsigned(rd_addr_reg)));

	-- Output logic: zero register + write-through bypass.
	-- process(all) = VHDL-2008 combinational process (all inputs in the
	-- sensitivity list). Assign rd_data in EVERY branch, otherwise you get a latch.
	-- Priority order: zero register > bypass > normal RAM read.
	-- (So writing to address 0 while reading 0 still returns 0.)
	output : process(all)
	begin
		if unsigned(rd_addr) = 0 then
			-- zero register: address 0 always reads 0, even if it was written
			rd_data <= (others => '0');
		elsif wr_en = '1' and rd_addr = wr_addr then
			-- write-through bypass: forward the data being written right now
			rd_data <= wr_data;
		else
			-- normal case: data from the memory array
			rd_data <= ram_rd_data;
		end if;
	end process;

end architecture;


-- Same behavior as arch, but the active-low asynchronous reset clears all
-- RAM locations. Because a block RAM cannot be reset, Quartus has to
-- implement this memory with flip-flops instead of a SYNC_RAM block.
-- (This is the difference to show in screenshot_2.png: arch -> SYNC_RAM box,
--  beh_reset -> lots of registers + muxes.)
--
-- Asynchronous reset pattern: res_n is in the sensitivity list and is checked
-- BEFORE rising_edge, so the reset takes effect immediately, without a clock.
architecture beh_reset of simple_dp_ram is
	subtype ram_entry_t is std_ulogic_vector(DATA_WIDTH - 1 downto 0);
	type ram_t is array(0 to 2**ADDR_WIDTH - 1) of ram_entry_t;

	signal ram         : ram_t;
	signal rd_addr_reg : std_ulogic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
	signal ram_rd_data : ram_entry_t;
begin

	sync : process(clk, res_n)
	begin
		if res_n = '0' then
			-- nested aggregate: every word, every bit = '0'
			ram         <= (others => (others => '0'));
			rd_addr_reg <= (others => '0');
		elsif rising_edge(clk) then
			if wr_en = '1' then
				ram(to_integer(unsigned(wr_addr))) <= wr_data;
			end if;
			rd_addr_reg <= rd_addr;
		end if;
	end process;

	ram_rd_data <= ram(to_integer(unsigned(rd_addr_reg)));

	-- identical output logic to arch
	output : process(all)
	begin
		if unsigned(rd_addr) = 0 then
			rd_data <= (others => '0');
		elsif wr_en = '1' and rd_addr = wr_addr then
			rd_data <= wr_data;
		else
			rd_data <= ram_rd_data;
		end if;
	end process;

end architecture;

library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.math_real.ALL;
use IEEE.numeric_std.ALL;

entity hw_fifo is
	generic (
		SIZE : integer := 32;
		REGS : integer := 8
	);
	port (
		r_data      : out std_logic_vector(SIZE-1 downto 0);
		w_data      : in  std_logic_vector(SIZE-1 downto 0);
		wr, rd      : in  std_logic;
		empty, full : out std_logic;
		clk, rst    : in  std_logic
	);
end entity hw_fifo;

architecture fsmd of hw_fifo is
	constant ADDR_WIDTH : integer := integer(ceil(log2(real(REGS))));

	signal r_addr, w_addr : std_logic_vector(ADDR_WIDTH-1 downto 0);
	signal w_enb          : std_logic;

	signal front,      rear      : integer := 0;
	signal front_next, rear_next : integer := 0;

	type queue_state_type is (enq, deq);
	signal last      : queue_state_type := deq;
	signal last_next : queue_state_type := deq;

	signal empty_reg  : std_logic := '1';
	signal empty_next : std_logic := '1';
	signal full_reg   : std_logic := '0';
	signal full_next  : std_logic := '0';
begin
	reg_file : entity work.reg_file(structural)
	generic map (
		SIZE, REGS
	)
	port map (
		r_addr, w_addr,
		'1',    w_enb,
		r_data, w_data,
		clk,    rst
	);

	comb : process (all)
	begin
		rear_next  <= rear;
		front_next <= front;
		w_enb      <= '0';

		if (wr and not full_reg) then
			rear_next <= (rear + 1) mod REGS;
			w_enb <= '1';
			last_next <= enq;
		end if;

		if (rd and not empty_reg) then
			front_next <= (front + 1) mod REGS;
			last_next <= deq;
		end if;

		case (last) is
			when enq =>
				if (rear = front) then
					full_next  <= '1';
				end if;
					
				empty_next <= '0';
			when deq =>
				if (rear = front) then
					empty_next <= '1';
				end if;
				
				full_next <= '0';
		end case;
	end process;

	rregs : process (clk, rst)
	begin
		if (rst = '1') then
			front     <= 0;
			rear      <= 0;
			last      <= deq;
			empty_reg <= '1';
			full_reg  <= '0';
		elsif (rising_edge(clk)) then
			front     <= front_next;
			rear      <= rear_next;
			last      <= last_next;
			empty_reg <= empty_next;
			full_reg  <= full_next;
		end if;
	end process rregs;


	w_addr <= std_logic_vector(to_unsigned(rear, ADDR_WIDTH));
	r_addr <= std_logic_vector(to_unsigned(front, ADDR_WIDTH));
	empty  <= empty_reg;
	full   <= full_reg;
end architecture fsmd;

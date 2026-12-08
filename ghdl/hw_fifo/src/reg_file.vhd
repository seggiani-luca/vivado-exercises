library IEEE;
use IEEE.std_logic_1164.ALL;

entity reg is
	generic (
		SIZE : integer := 32
	);
	port (
		d_in          : in  std_logic_vector(SIZE-1 downto 0);
		d_out         : out std_logic_vector(SIZE-1 downto 0);
		out_enb, load : in  std_logic;
		clk,     rst  : in  std_logic
	);
end entity reg;

architecture behavioral of reg is
	signal d_latch : std_logic_vector(SIZE-1 downto 0);
begin
	regs: process (clk)
	begin
		if (rising_edge(clk)) then
			if (rst = '1') then
				d_latch <= (others => '0');
			elsif (load = '1') then
				d_latch <= d_in;
			end if;
		end if;
	end process regs;

	output: process (d_latch, out_enb)
	begin
		if (out_enb = '1') then
			d_out <= d_latch;
		else
			d_out <= (others => 'Z');
		end if;
	end process output;
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.math_real.ALL;
use IEEE.numeric_std.ALL;

entity decode is
	generic (
		SIZE : integer := 8
	);
	port (
		a_in  : in  std_logic_vector(integer(ceil(log2(real(SIZE))))-1 downto 0);
		s_out : out std_logic_vector(SIZE-1 downto 0);
		enb   : in  std_logic
	);
end entity decode;

architecture behavioral of decode is
begin
	process(all)
	begin
		s_out <= (others => '0');

		if enb = '1' and not is_x(a_in) then
			s_out(to_integer(unsigned(a_in))) <= '1';
		end if;
	end process;
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.math_real.ALL;

entity reg_file is
	generic (
		SIZE : integer := 32;
		REGS : integer := 8
	);
	port (
        r_addr, w_addr : in  std_logic_vector(integer(ceil(log2(real(REGS))))-1 downto 0);
		r_enb,  w_enb  : in  std_logic;
		r_data         : out std_logic_vector(SIZE-1 downto 0);
		w_data         : in  std_logic_vector(SIZE-1 downto 0);
		clk, rst       : in  std_logic
	);
end entity reg_file;

architecture structural of reg_file is
	signal w_di : std_logic_vector(REGS-1 downto 0);
	signal r_di : std_logic_vector(REGS-1 downto 0);
begin
	r_decode : entity work.decode(behavioral)
	generic map (
		SIZE => REGS
	)
	port map (
		a_in  => r_addr,
		s_out => r_di,
		enb   => r_enb
	);
	
	w_decode : entity work.decode(behavioral)
	generic map (
		SIZE => REGS
	)
	port map (
		a_in  => w_addr,
		s_out => w_di,
		enb   => w_enb
	);

	gen_regs: for i in 0 to REGS-1 generate
	begin
		reg : entity work.reg(behavioral)
		generic map (
			SIZE => SIZE
		)
		port map (
			d_in    => w_data,
			d_out   => r_data,
			out_enb => r_di(i),
			load    => w_di(i),
			clk     => clk,
			rst     => rst
		);
	end generate gen_regs;
end architecture structural;

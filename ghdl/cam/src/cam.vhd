library IEEE;
use IEEE.std_logic_1164.ALL;

entity key_file is
	port (
		key_in   : in  std_logic_vector(15 downto 0);
		wr_en    : in  std_logic;
		addr_in  : in  std_logic_vector(1 downto 0);
		addr_out : out std_logic_vector(1 downto 0);
		hit      : out std_logic;
		clk, rst : in  std_logic
	);
end entity;

architecture behavioral of key_file is
	signal key_regi0 : std_logic_vector(15 downto 0);
	signal key_next0 : std_logic_vector(15 downto 0);
	signal key_regi1 : std_logic_vector(15 downto 0);
	signal key_next1 : std_logic_vector(15 downto 0);
	signal key_regi2 : std_logic_vector(15 downto 0);
	signal key_next2 : std_logic_vector(15 downto 0);
	signal key_regi3 : std_logic_vector(15 downto 0);
	signal key_next3 : std_logic_vector(15 downto 0);

	signal valid0, valid1, valid2, valid3 : std_logic := '0';
	signal valid0_next, valid1_next, valid2_next, valid3_next : std_logic := '0';
begin
	comb : process (all)
	begin
		key_next0 <= key_regi0;
		key_next1 <= key_regi1;
		key_next2 <= key_regi2;
		key_next3 <= key_regi3;

		valid0_next <= valid0;
    	valid1_next <= valid1;
    	valid2_next <= valid2;
    	valid3_next <= valid3;

		if (wr_en = '1') then
			case (addr_in) is
				when "00" =>
					key_next0 <= key_in;
					valid0_next <= '1';
				when "01" =>
					key_next1 <= key_in;
					valid1_next <= '1';
				when "10" =>
					key_next2 <= key_in;
					valid2_next <= '1';
				when "11" =>
					key_next3 <= key_in;
					valid3_next <= '1';
    			when others => null;
			end case;
		end if;
	end process comb;

	regs : process (clk)
	begin
		if (rising_edge(clk)) then
			if (rst = '1') then
				key_regi0 <= (others => '0');
				key_regi1 <= (others => '0');
				key_regi2 <= (others => '0');
				key_regi3 <= (others => '0');
				valid0 <= '0';
				valid1 <= '0';
				valid2 <= '0';
				valid3 <= '0';
			else
				key_regi0 <= key_next0;
				key_regi1 <= key_next1;
				key_regi2 <= key_next2;
				key_regi3 <= key_next3;
				valid0 <= valid0_next;
				valid1 <= valid1_next;
				valid2 <= valid2_next;
				valid3 <= valid3_next;
			end if;
		end if;
	end process regs;

	hit <= '1' when (key_in = key_regi0 and valid0 = '1') else
	       '1' when (key_in = key_regi1 and valid1 = '1') else
	       '1' when (key_in = key_regi2 and valid2 = '1') else
	       '1' when (key_in = key_regi3 and valid3 = '1') else
		   '0';
	
	addr_out <= "00" when (key_in = key_regi0 and valid0 = '1') else
	            "01" when (key_in = key_regi1 and valid1 = '1') else
	            "10" when (key_in = key_regi2 and valid2 = '1') else
	            "11" when (key_in = key_regi3 and valid3 = '1') else
		        "00";
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL;

entity rep_point is
    port (
        addr_out : out std_logic_vector(1 downto 0);
		adv      : in  std_logic;
        clk, rst : in  std_logic
    );
end entity rep_point;

architecture behavioral of rep_point is
    signal addr_reg : unsigned(1 downto 0);
begin
    process(clk, rst)
    begin
        if (rst = '1') then
            addr_reg <= "00";
        elsif (rising_edge(clk) and adv = '1') then
            addr_reg <= unsigned(addr_reg) + 1;
        end if;
    end process;

    addr_out <= std_logic_vector(addr_reg);
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL;

entity cam is
	port (
		data_in  : in  std_logic_vector(2 downto 0);
		data_out : out std_logic_vector(2 downto 0);
		key_in   : in  std_logic_vector(15 downto 0);
		wr_en    : in  std_logic;
		clk, rst : in  std_logic
	);
end entity cam;

architecture structural of cam is
	signal addr_rep      : std_logic_vector(1 downto 0);
	signal addr_match    : std_logic_vector(1 downto 0);
	signal addr_rep_act  : std_logic_vector(1 downto 0);

	signal hit : std_logic;
begin
	reg_file : entity work.reg_file(structural)
	generic map (
		SIZE => 3,
		REGS => 4
	)
	port map (
		r_addr => addr_match,
		w_addr => addr_rep_act,
		r_enb  => '1',
		w_enb  => wr_en,
		r_data => data_out,
		w_data => data_in,
		clk    => clk,
		rst    => rst
	);

	rep_point : entity work.rep_point(behavioral)
	port map (
		addr_out => addr_rep,
		adv => wr_en and not hit,
		clk => clk,
		rst => rst
	);

	addr_rep_act <= addr_rep when (hit = '0') else
					addr_match;

	key_file : entity work.key_file(behavioral)
	port map (
		key_in   => key_in,
		wr_en    => wr_en,
		addr_in  => addr_rep_act,
		addr_out => addr_match,
		hit      => hit,
		clk      => clk,
		rst      => rst
	);
end architecture structural;

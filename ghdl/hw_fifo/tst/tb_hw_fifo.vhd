library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL;
use std.env.ALL;

entity tb_hw_fifo is
end entity tb_hw_fifo;

architecture behavioral of tb_hw_fifo is
	constant SIZE  : integer := 16;
    constant REGS  : integer := 8;
    constant COUNT : integer := 32;

    signal r_data      : std_logic_vector(SIZE-1 downto 0);
    signal w_data      : std_logic_vector(SIZE-1 downto 0);
    signal wr, rd      : std_logic := '0';
    signal empty, full : std_logic;
    signal clk, rst    : std_logic := '0';

    signal writer_done : std_logic := '0';
    signal reader_done : std_logic := '0';
begin
	dut : entity work.hw_fifo(fsmd)
    generic map (
        SIZE => SIZE,
        REGS => REGS
    )
    port map (
        r_data => r_data,
        w_data => w_data,
        wr     => wr,
        rd     => rd,
        empty  => empty,
        full   => full,
        clk    => clk,
        rst    => rst
    );

    clock : process
    begin
        loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
    end process;

    reset : process
    begin
        rst <= '1';
        wait for 25 ns;
        rst <= '0';
        wait;
    end process;

	writer : process
    begin
        wait until rst = '0';

        for i in 0 to COUNT-1 loop

            loop
                wait until falling_edge(clk);
                exit when full = '0';
            end loop;

            w_data <= std_logic_vector(to_unsigned(i, SIZE));
            wr <= '1';

            wait until rising_edge(clk);
            wr <= '0';

        end loop;

        writer_done <= '1';
        wait;
    end process;

	reader : process
        variable expected : integer := 0;
    begin
        wait until rst = '0';

        for i in 0 to COUNT-1 loop

            loop
                wait until falling_edge(clk);
                exit when empty = '0';
            end loop;

            assert r_data = std_logic_vector(to_unsigned(expected, SIZE))
                report "FIFO data mismatch: expected " &
                       integer'image(expected) &
                       ", received " &
                       integer'image(to_integer(unsigned(r_data)))
                severity error;

            rd <= '1';

            wait until rising_edge(clk);
            rd <= '0';

            expected := expected + 1;

        end loop;

        reader_done <= '1';
        wait;
    end process;

    completion : process
    begin
        wait until writer_done = '1' and reader_done = '1';

		assert false
			report "FIFO TEST PASSED"
			severity note;

		finish;
    end process;

    watchdog : process
    begin
        wait for 500 ns;

        assert false
            report "FIFO TEST TIMEOUT"
            severity failure;

        wait;
    end process;
end architecture behavioral;

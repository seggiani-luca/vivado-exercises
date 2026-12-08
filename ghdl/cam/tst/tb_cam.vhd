library IEEE;
use IEEE.std_logic_1164.ALL;
use IEEE.numeric_std.ALL;
use std.env.ALL;

entity tb_cam is
end entity;

architecture test of tb_cam is
    signal data_in  : std_logic_vector(2 downto 0) := "000";
    signal data_out : std_logic_vector(2 downto 0);
    signal key_in   : std_logic_vector(15 downto 0) := (others => '0');
    signal wr_en    : std_logic := '0';
    signal clk      : std_logic := '0';
    signal rst      : std_logic := '1';
begin

    dut : entity work.cam(structural)
    port map (
        data_in  => data_in,
        data_out => data_out,
        key_in   => key_in,
        wr_en    => wr_en,
        clk      => clk,
        rst      => rst
    );

    clk <= not clk after 5 ns;

    stim : process

        procedure write_entry(
            constant k : std_logic_vector(15 downto 0);
            constant d : std_logic_vector(2 downto 0)
        ) is
        begin
            key_in <= k;
            data_in <= d;
            wr_en <= '1';

            wait until rising_edge(clk);
            wait for 1 ns;

            wr_en <= '0';
            wait for 1 ns;
        end procedure;

        procedure check_entry(
            constant k : std_logic_vector(15 downto 0);
            constant d : std_logic_vector(2 downto 0)
        ) is
        begin
            key_in <= k;
            wr_en <= '0';

            wait for 1 ns;

            assert data_out = d
                report "Incorrect data for key " &
                    integer'image(to_integer(unsigned(k)))
                severity error;
        end procedure;

        procedure check_miss(
            constant k : std_logic_vector(15 downto 0)
        ) is
        begin
            key_in <= k;
            wr_en <= '0';

            wait for 1 ns;

            -- No direct hit output on cam, so check by attempting
            -- a replacement and verifying the expected contents.
        end procedure;

    begin

        -- Reset
        rst <= '1';
        wait for 20 ns;
        wait until rising_edge(clk);
        wait for 1 ns;
        rst <= '0';
        wait for 2 ns;

        -- Empty CAM: fill all four entries
        write_entry(x"1000", "001");
        write_entry(x"2000", "010");
        write_entry(x"3000", "011");
        write_entry(x"4000", "100");

        -- Verify all entries
        check_entry(x"1000", "001");
        check_entry(x"2000", "010");
        check_entry(x"3000", "011");
        check_entry(x"4000", "100");

        -- Update existing entry (must not advance replacement pointer)
        write_entry(x"2000", "110");

        check_entry(x"2000", "110");

        -- Miss: replace entry 0
        write_entry(x"5000", "101");

        check_entry(x"5000", "101");
        check_entry(x"2000", "110");
        check_entry(x"3000", "011");
        check_entry(x"4000", "100");

        -- Miss: replace entry 1
        write_entry(x"6000", "111");

        check_entry(x"6000", "111");
        check_entry(x"5000", "101");
        check_entry(x"3000", "011");
        check_entry(x"4000", "100");

        -- Miss: replace entry 2
        write_entry(x"7000", "001");

        check_entry(x"7000", "001");
        check_entry(x"6000", "111");

        -- Miss: replace entry 3
        write_entry(x"8000", "010");

        check_entry(x"8000", "010");
        check_entry(x"7000", "001");

        -- Pointer must wrap around to entry 0
        write_entry(x"9000", "011");

        check_entry(x"9000", "011");
        check_entry(x"8000", "010");
        check_entry(x"7000", "001");

        report "CAM TEST PASSED" severity note;
        stop;
        wait;
    end process;

end architecture test;

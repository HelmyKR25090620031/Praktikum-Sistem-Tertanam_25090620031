library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library work;
use work.bcd7seg_pkg.all;

entity tb_js14_system is end entity;

architecture sim of tb_js14_system is
    signal clk       : STD_LOGIC := '0';
    signal rst_async : STD_LOGIC := '0';
    signal btn_load  : STD_LOGIC := '0';
    signal sw        : STD_LOGIC_VECTOR(3 downto 0) := "0000";
    signal seg       : STD_LOGIC_VECTOR(6 downto 0);
    signal an        : STD_LOGIC_VECTOR(3 downto 0);
    constant T : time := 10 ns;
begin
    clk <= not clk after T/2;

    uut: entity work.js13_sim_system
        port map (clk => clk, rst_async => rst_async, btn_load => btn_load,
                  sw => sw, seg => seg, an => an);

    stim: process
    begin
        -- reset asinkron (tidak selaras clock)
        wait for 23 ns;  rst_async <= '1';
        wait for 47 ns;  rst_async <= '0';
        wait for 31 ns;
        assert seg = bcd_to_seg("0000") report "GAGAL: setelah reset harus digit 0" severity error;

        -- load digit 5
        sw <= "0101";  wait for 13 ns;
        btn_load <= '1';  wait for 57 ns;  btn_load <= '0';
        wait for 60 ns;
        assert seg = bcd_to_seg("0101") report "GAGAL: digit 5 tidak termuat" severity error;

        -- load digit 9
        sw <= "1001";  wait for 17 ns;
        btn_load <= '1';  wait for 63 ns;  btn_load <= '0';
        wait for 60 ns;
        assert seg = bcd_to_seg("1001") report "GAGAL: digit 9 tidak termuat" severity error;

        -- reset di tengah operasi
        rst_async <= '1';  wait for 33 ns;  rst_async <= '0';
        wait for 40 ns;
        assert seg = bcd_to_seg("0000") report "GAGAL: reset tidak mengembalikan digit 0" severity error;

        report "tb_js14_system selesai" severity note;
        wait;
    end process;
end architecture;
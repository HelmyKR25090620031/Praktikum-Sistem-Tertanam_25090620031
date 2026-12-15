library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library work;

entity js13_sim_system is
    port ( clk       : in  STD_LOGIC;
           rst_async : in  STD_LOGIC;                      -- tombol reset (asinkron)
           btn_load  : in  STD_LOGIC;                      -- tombol load (asinkron)
           sw        : in  STD_LOGIC_VECTOR(3 downto 0);   -- data BCD
           seg       : out STD_LOGIC_VECTOR(6 downto 0);
           an        : out STD_LOGIC_VECTOR(3 downto 0) );
end entity;

architecture rtl of js13_sim_system is
    signal rst_meta, rst_sync : STD_LOGIC := '1';
    signal btn_meta, btn_sync, btn_prev : STD_LOGIC := '0';
    signal load_pulse : STD_LOGIC;
    signal digit_reg  : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');

    attribute ASYNC_REG : string;
    attribute ASYNC_REG of rst_meta : signal is "TRUE";
    attribute ASYNC_REG of rst_sync : signal is "TRUE";
    attribute ASYNC_REG of btn_meta : signal is "TRUE";
    attribute ASYNC_REG of btn_sync : signal is "TRUE";
begin
    -- Reset synchronizer: aktif asinkron, dilepas sinkron terhadap clk
    process(clk, rst_async)
    begin
        if rst_async = '1' then
            rst_meta <= '1';
            rst_sync <= '1';
        elsif rising_edge(clk) then
            rst_meta <= '0';
            rst_sync <= rst_meta;
        end if;
    end process;

    -- Synchronizer 2 flip-flop untuk tombol + deteksi tepi naik
    process(clk)
    begin
        if rising_edge(clk) then
            btn_meta <= btn_load;
            btn_sync <= btn_meta;
            btn_prev <= btn_sync;
        end if;
    end process;
    load_pulse <= btn_sync and (not btn_prev);

    -- Register data: reset sinkron, load saat ada pulsa
    process(clk)
    begin
        if rising_edge(clk) then
            if rst_sync = '1' then
                digit_reg <= (others => '0');
            elsif load_pulse = '1' then
                digit_reg <= sw;
            end if;
        end if;
    end process;

    u_seg : entity work.seven_seg_driver
        port map (digit => digit_reg, seg => seg);

    an <= "1110";   -- hanya digit paling kanan menyala
end architecture;
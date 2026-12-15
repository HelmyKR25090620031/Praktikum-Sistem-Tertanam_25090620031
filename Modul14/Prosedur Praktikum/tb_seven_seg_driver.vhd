library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_seven_seg_driver is end entity;

architecture sim of tb_seven_seg_driver is
    signal digit : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal seg   : STD_LOGIC_VECTOR(6 downto 0);
    type seg_tab is array (0 to 9) of STD_LOGIC_VECTOR(6 downto 0);
    constant EXP : seg_tab := ("1000000","1111001","0100100","0110000","0011001",
                               "0010010","0000010","1111000","0000000","0010000");
begin
    uut: entity work.seven_seg_driver port map (digit => digit, seg => seg);

    process
    begin
        for i in 0 to 9 loop
            digit <= STD_LOGIC_VECTOR(to_unsigned(i, 4));
            wait for 10 ns;
            assert seg = EXP(i)
                report "GAGAL pada digit " & integer'image(i) severity error;
        end loop;
        report "tb_seven_seg_driver selesai" severity note;
        wait;
    end process;
end architecture;
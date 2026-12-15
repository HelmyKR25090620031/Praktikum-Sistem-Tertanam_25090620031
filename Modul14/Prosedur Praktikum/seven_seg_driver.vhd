library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library work;
use work.bcd7seg_pkg.all;

entity seven_seg_driver is
    port ( digit : in  STD_LOGIC_VECTOR(3 downto 0);
           seg   : out STD_LOGIC_VECTOR(6 downto 0) );
end entity;

architecture Behavioral of seven_seg_driver is
begin
    seg <= bcd_to_seg(digit);
end architecture;
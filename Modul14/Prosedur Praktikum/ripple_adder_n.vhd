library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ripple_adder_n is
    generic ( N : integer := 8 );
    port ( a, b : in  STD_LOGIC_VECTOR(N-1 downto 0);
           cin  : in  STD_LOGIC;
           sum  : out STD_LOGIC_VECTOR(N-1 downto 0);
           cout : out STD_LOGIC );
end entity;

architecture Structural of ripple_adder_n is
    signal carry : STD_LOGIC_VECTOR(N downto 0);
begin
    carry(0) <= cin;
    cout     <= carry(N);

    GEN_FA: for i in 0 to N-1 generate
        sum(i)     <= a(i) xor b(i) xor carry(i);
        carry(i+1) <= (a(i) and b(i)) or (a(i) and carry(i)) or (b(i) and carry(i));
    end generate GEN_FA;
end architecture;
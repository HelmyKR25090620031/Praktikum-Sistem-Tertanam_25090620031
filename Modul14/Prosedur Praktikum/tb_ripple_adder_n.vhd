library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ripple_adder_n is end entity;

architecture sim of tb_ripple_adder_n is
    type int_array is array (0 to 2) of integer;
    constant WIDTHS : int_array := (4, 8, 16);
begin
    GEN_TB: for k in 0 to 2 generate
        constant N : integer := WIDTHS(k);
        signal a, b : STD_LOGIC_VECTOR(N-1 downto 0) := (others => '0');
        signal cin  : STD_LOGIC := '0';
        signal sum  : STD_LOGIC_VECTOR(N-1 downto 0);
        signal cout : STD_LOGIC;
    begin
        uut: entity work.ripple_adder_n
            generic map (N => N)
            port map (a => a, b => b, cin => cin, sum => sum, cout => cout);

        stim: process
            variable exp_v : unsigned(N downto 0);
            variable ci    : integer;
        begin
            for i in 0 to 255 loop
                a  <= STD_LOGIC_VECTOR(to_unsigned((i * 7919)        mod (2**N), N));
                b  <= STD_LOGIC_VECTOR(to_unsigned((i * 104729 + 13) mod (2**N), N));
                ci := i mod 2;
                if ci = 1 then cin <= '1'; else cin <= '0'; end if;
                wait for 10 ns;
                exp_v := resize(unsigned(a), N+1) + resize(unsigned(b), N+1) + to_unsigned(ci, N+1);
                assert (cout & sum) = STD_LOGIC_VECTOR(exp_v)
                    report "GAGAL N=" & integer'image(N) & " pada i=" & integer'image(i)
                    severity error;
            end loop;

            -- kasus tepi: semua '1' + 0 + cin=1 harus menghasilkan sum=0 dan cout=1
            a <= (others => '1'); b <= (others => '0'); cin <= '1';
            wait for 10 ns;
            assert cout = '1' and unsigned(sum) = 0
                report "GAGAL kasus tepi N=" & integer'image(N) severity error;

            report "Selesai N=" & integer'image(N) severity note;
            wait;
        end process;
    end generate GEN_TB;
end architecture;
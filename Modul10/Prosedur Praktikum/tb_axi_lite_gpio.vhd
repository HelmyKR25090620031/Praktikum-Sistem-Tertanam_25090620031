library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_axi_lite_gpio is
end tb_axi_lite_gpio;

architecture Behavioral of tb_axi_lite_gpio is
    signal S_AXI_ACLK    : STD_LOGIC := '0';
    signal S_AXI_ARESETN : STD_LOGIC := '0';
    signal S_AXI_AWADDR  : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal S_AXI_AWVALID : STD_LOGIC := '0';
    signal S_AXI_AWREADY : STD_LOGIC;
    signal S_AXI_WDATA   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal S_AXI_WVALID  : STD_LOGIC := '0';
    signal S_AXI_WREADY  : STD_LOGIC;
    signal S_AXI_BRESP   : STD_LOGIC_VECTOR(1 downto 0);
    signal S_AXI_BVALID  : STD_LOGIC;
    signal S_AXI_BREADY  : STD_LOGIC := '0';
    signal S_AXI_ARADDR  : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal S_AXI_ARVALID : STD_LOGIC := '0';
    signal S_AXI_ARREADY : STD_LOGIC;
    signal S_AXI_RDATA   : STD_LOGIC_VECTOR(31 downto 0);
    signal S_AXI_RRESP   : STD_LOGIC_VECTOR(1 downto 0);
    signal S_AXI_RVALID  : STD_LOGIC;
    signal S_AXI_RREADY  : STD_LOGIC := '0';
    signal gpio_out      : STD_LOGIC_VECTOR(15 downto 0);

    constant CLK_PERIOD : time := 10 ns; -- 100 MHz
begin

    uut: entity work.axi_lite_gpio_v1_0
        port map (
            S_AXI_ACLK    => S_AXI_ACLK,
            S_AXI_ARESETN => S_AXI_ARESETN,
            S_AXI_AWADDR  => S_AXI_AWADDR,
            S_AXI_AWVALID => S_AXI_AWVALID,
            S_AXI_AWREADY => S_AXI_AWREADY,
            S_AXI_WDATA   => S_AXI_WDATA,
            S_AXI_WVALID  => S_AXI_WVALID,
            S_AXI_WREADY  => S_AXI_WREADY,
            S_AXI_BRESP   => S_AXI_BRESP,
            S_AXI_BVALID  => S_AXI_BVALID,
            S_AXI_BREADY  => S_AXI_BREADY,
            S_AXI_ARADDR  => S_AXI_ARADDR,
            S_AXI_ARVALID => S_AXI_ARVALID,
            S_AXI_ARREADY => S_AXI_ARREADY,
            S_AXI_RDATA   => S_AXI_RDATA,
            S_AXI_RRESP   => S_AXI_RRESP,
            S_AXI_RVALID  => S_AXI_RVALID,
            S_AXI_RREADY  => S_AXI_RREADY,
            gpio_out      => gpio_out
        );

    clk_process : process
    begin
        S_AXI_ACLK <= '0'; wait for CLK_PERIOD / 2;
        S_AXI_ACLK <= '1'; wait for CLK_PERIOD / 2;
    end process;

    stim_proc: process
        -- Prosedur Transaksi Tulis AXI4-Lite
        procedure axi_write(
            constant addr : in STD_LOGIC_VECTOR(3 downto 0);
            constant data : in STD_LOGIC_VECTOR(31 downto 0)
        ) is
        begin
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_AWADDR  <= addr;
            S_AXI_AWVALID <= '1';
            S_AXI_WDATA   <= data;
            S_AXI_WVALID  <= '1';
            S_AXI_BREADY  <= '1';

            wait until rising_edge(S_AXI_ACLK) and (S_AXI_AWREADY = '1' and S_AXI_WREADY = '1');
            wait for 1 ns;
            S_AXI_AWVALID <= '0';
            S_AXI_WVALID  <= '0';

            if S_AXI_BVALID /= '1' then
                wait until rising_edge(S_AXI_ACLK) and (S_AXI_BVALID = '1');
            end if;
            wait for 1 ns;
            S_AXI_BREADY <= '0';
        end procedure;

        -- Prosedur Transaksi Baca AXI4-Lite
        procedure axi_read(
            constant addr     : in  STD_LOGIC_VECTOR(3 downto 0);
            variable read_val : out STD_LOGIC_VECTOR(31 downto 0)
        ) is
        begin
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_ARADDR  <= addr;
            S_AXI_ARVALID <= '1';
            S_AXI_RREADY  <= '1';

            wait until rising_edge(S_AXI_ACLK) and (S_AXI_ARREADY = '1');
            wait for 1 ns;
            S_AXI_ARVALID <= '0';

            if S_AXI_RVALID /= '1' then
                wait until rising_edge(S_AXI_ACLK) and (S_AXI_RVALID = '1');
            end if;
            read_val := S_AXI_RDATA;
            wait for 1 ns;
            S_AXI_RREADY <= '0';
        end procedure;

        variable rx_data : STD_LOGIC_VECTOR(31 downto 0);
    begin
        -- Reset aktif-rendah
        S_AXI_ARESETN <= '0';
        wait for 50 ns;
        S_AXI_ARESETN <= '1';
        wait for 20 ns;

        -- 1. Tulis 0x0000A55A ke reg0 (Alamat 0x0) -> Cek gpio_out = 0xA55A
        axi_write(x"0", x"0000A55A");
        wait for 20 ns;
        assert (gpio_out = x"A55A")
            report "GAGAL Write reg0: gpio_out tidak bernilai 0xA55A!" severity error;

        -- 2. Tulis 0x12345678 ke reg1 (Alamat 0x4)
        axi_write(x"4", x"12345678");
        wait for 20 ns;

        -- 3. Baca kembali reg0 (Alamat 0x0)
        axi_read(x"0", rx_data);
        assert (rx_data = x"0000A55A")
            report "GAGAL Read reg0: Data tidak sesuai!" severity error;

        -- 4. Baca kembali reg1 (Alamat 0x4)
        axi_read(x"4", rx_data);
        assert (rx_data = x"12345678")
            report "GAGAL Read reg1: Data tidak sesuai!" severity error;

        wait for 50 ns;
        assert false report "SIMULASI AXI4-LITE SELESAI: Write & Read FSM terverifikasi!" severity note;
        wait;
    end process;

end Behavioral;
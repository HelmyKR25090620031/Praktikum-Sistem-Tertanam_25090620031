library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity axi_lite_gpio_v1_0 is
    Generic (
        C_S_AXI_ADDR_WIDTH : integer := 4;  -- 4 register -> 4 alamat (2 bit + 2 bit byte)
        C_S_AXI_DATA_WIDTH : integer := 32
    );
    Port (
        S_AXI_ACLK    : in  STD_LOGIC;
        S_AXI_ARESETN : in  STD_LOGIC;
        S_AXI_AWADDR  : in  STD_LOGIC_VECTOR(C_S_AXI_ADDR_WIDTH-1 downto 0);
        S_AXI_AWVALID : in  STD_LOGIC;
        S_AXI_AWREADY : out STD_LOGIC;
        S_AXI_WDATA   : in  STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0);
        S_AXI_WVALID  : in  STD_LOGIC;
        S_AXI_WREADY  : out STD_LOGIC;
        S_AXI_BRESP   : out STD_LOGIC_VECTOR(1 downto 0);
        S_AXI_BVALID  : out STD_LOGIC;
        S_AXI_BREADY  : in  STD_LOGIC;
        S_AXI_ARADDR  : in  STD_LOGIC_VECTOR(C_S_AXI_ADDR_WIDTH-1 downto 0);
        S_AXI_ARVALID : in  STD_LOGIC;
        S_AXI_ARREADY : out STD_LOGIC;
        S_AXI_RDATA   : out STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0);
        S_AXI_RRESP   : out STD_LOGIC_VECTOR(1 downto 0);
        S_AXI_RVALID  : out STD_LOGIC;
        S_AXI_RREADY  : in  STD_LOGIC;
        gpio_out      : out STD_LOGIC_VECTOR(15 downto 0) -- Dihubungkan ke LED
    );
end axi_lite_gpio_v1_0;

architecture Behavioral of axi_lite_gpio_v1_0 is
    -- Sinyal internal handshake AXI4-Lite
    signal axi_awaddr  : STD_LOGIC_VECTOR(C_S_AXI_ADDR_WIDTH-1 downto 0) := (others => '0');
    signal axi_awready : STD_LOGIC := '0';
    signal axi_wready  : STD_LOGIC := '0';
    signal axi_bresp   : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal axi_bvalid  : STD_LOGIC := '0';
    signal axi_araddr  : STD_LOGIC_VECTOR(C_S_AXI_ADDR_WIDTH-1 downto 0) := (others => '0');
    signal axi_arready : STD_LOGIC := '0';
    signal axi_rdata   : STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0) := (others => '0');
    signal axi_rresp   : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal axi_rvalid  : STD_LOGIC := '0';
    signal aw_en       : STD_LOGIC := '1';

    -- 4 Register 32-bit (Offset 0x0, 0x4, 0x8, 0xC)
    signal reg0 : STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0) := (others => '0');
    signal reg1 : STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0) := (others => '0');
    signal reg2 : STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0) := (others => '0');
    signal reg3 : STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0) := (others => '0');

    signal slv_reg_wren : STD_LOGIC;
    signal slv_reg_rden : STD_LOGIC;
begin

    S_AXI_AWREADY <= axi_awready;
    S_AXI_WREADY  <= axi_wready;
    S_AXI_BRESP   <= axi_bresp;
    S_AXI_BVALID  <= axi_bvalid;
    S_AXI_ARREADY <= axi_arready;
    S_AXI_RDATA   <= axi_rdata;
    S_AXI_RRESP   <= axi_rresp;
    S_AXI_RVALID  <= axi_rvalid;

    -- Pemetaan reg0(15:0) ke output LED
    gpio_out <= reg0(15 downto 0);

    ------------------------------------------------------------------
    -- 1. HANDSHAKE WRITE ADDRESS (AWREADY & AWADDR)
    ------------------------------------------------------------------
    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_awready <= '0';
                aw_en       <= '1';
                axi_awaddr  <= (others => '0');
            else
                if (axi_awready = '0' and S_AXI_AWVALID = '1' and S_AXI_WVALID = '1' and aw_en = '1') then
                    axi_awready <= '1';
                    aw_en       <= '0';
                    axi_awaddr  <= S_AXI_AWADDR;
                elsif (S_AXI_BREADY = '1' and axi_bvalid = '1') then
                    aw_en       <= '1';
                    axi_awready <= '0';
                else
                    axi_awready <= '0';
                end if;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- 2. HANDSHAKE WRITE DATA (WREADY)
    ------------------------------------------------------------------
    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_wready <= '0';
            else
                if (axi_wready = '0' and S_AXI_WVALID = '1' and S_AXI_AWVALID = '1' and aw_en = '1') then
                    axi_wready <= '1';
                else
                    axi_wready <= '0';
                end if;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- 3. PENULISAN KE REGISTER (reg0 .. reg3)
    ------------------------------------------------------------------
    slv_reg_wren <= axi_wready and S_AXI_WVALID and axi_awready and S_AXI_AWVALID;

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                reg0 <= (others => '0');
                reg1 <= (others => '0');
                reg2 <= (others => '0');
                reg3 <= (others => '0');
            elsif slv_reg_wren = '1' then
                case axi_awaddr(3 downto 2) is
                    when "00"   => reg0 <= S_AXI_WDATA; -- Alamat 0x0
                    when "01"   => reg1 <= S_AXI_WDATA; -- Alamat 0x4
                    when "10"   => reg2 <= S_AXI_WDATA; -- Alamat 0x8
                    when others => reg3 <= S_AXI_WDATA; -- Alamat 0xC
                end case;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- 4. WRITE RESPONSE CHANNEL (BVALID & BRESP)
    ------------------------------------------------------------------
    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_bvalid <= '0';
                axi_bresp  <= "00";
            else
                if (axi_awready = '1' and S_AXI_AWVALID = '1' and axi_wready = '1' and S_AXI_WVALID = '1' and axi_bvalid = '0') then
                    axi_bvalid <= '1';
                    axi_bresp  <= "00"; -- OKAY response
                elsif (S_AXI_BREADY = '1' and axi_bvalid = '1') then
                    axi_bvalid <= '0';
                end if;
            end if;
        end if;
    end process;

    ------------------------------------------------------------------
    -- 5. READ ADDRESS & READ DATA CHANNEL (ARREADY, RVALID, RDATA)
    ------------------------------------------------------------------
    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_arready <= '0';
                axi_araddr  <= (others => '0');
            else
                if (axi_arready = '0' and S_AXI_ARVALID = '1') then
                    axi_arready <= '1';
                    axi_araddr  <= S_AXI_ARADDR;
                else
                    axi_arready <= '0';
                end if;
            end if;
        end if;
    end process;

    slv_reg_rden <= axi_arready and S_AXI_ARVALID and (not axi_rvalid);

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_rvalid <= '0';
                axi_rresp  <= "00";
                axi_rdata  <= (others => '0');
            else
                if slv_reg_rden = '1' then
                    axi_rvalid <= '1';
                    axi_rresp  <= "00"; -- OKAY response
                    case axi_araddr(3 downto 2) is
                        when "00"   => axi_rdata <= reg0;
                        when "01"   => axi_rdata <= reg1;
                        when "10"   => axi_rdata <= reg2;
                        when others => axi_rdata <= reg3;
                    end case;
                elsif (axi_rvalid = '1' and S_AXI_RREADY = '1') then
                    axi_rvalid <= '0';
                end if;
            end if;
        end if;
    end process;

end Behavioral; 
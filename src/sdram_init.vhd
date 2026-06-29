----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/20/2026 10:21:44 AM
-- Design Name: 
-- Module Name: sdram_init - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;
use work.sdram_package.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity sdram_init is
    generic(
        SDRAM_ADDR_WIDTH    : natural := 12;
        SDRAM_BANK_WIDTH    : natural := 2;
        SDRAM_CORE_FREQ_MHZ : natural := 100;
        POWER_ON_WAIT_US    : natural := 150;
        TRP_WAIT_NS         : natural := 20;
        TRFC_WAIT_NS        : natural := 70;
        TRMD_WAIT_NS        : natural := 20;
        AUTO_REFRESH_CYCLE  : natural := 5
    );
    Port ( core_clk     : in STD_LOGIC;
           core_rst_n   : in STD_LOGIC;
           init_cmd     : out STD_LOGIC_VECTOR (3 downto 0);
           init_ba      : out STD_LOGIC_VECTOR ( (SDRAM_BANK_WIDTH - 1) downto 0);
           init_addr    : out STD_LOGIC_VECTOR ((SDRAM_ADDR_WIDTH - 1) downto 0);
           init_comp    : out STD_LOGIC);
end sdram_init;

architecture Behavioral of sdram_init is
constant pwr_on_wait_count  : natural := calc_wait_count_mhz(POWER_ON_WAIT_US, SDRAM_CORE_FREQ_MHZ);
constant trfc_wait_count    : natural := calc_wait_count_ns(TRFC_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trp_wait_count     : natural := calc_wait_count_ns(TRP_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trmd_wait_count    : natural := calc_wait_count_ns(TRMD_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant max_state_cnt      : natural := max3(trfc_wait_count, trp_wait_count, trmd_wait_count);
signal power_on_count       : unsigned ((clog2(pwr_on_wait_count) - 1) downto 0);
signal wait_state_count     : unsigned ((clog2(max_state_cnt) - 1) downto 0);
signal refresh_count        : unsigned (3 downto 0);
signal reset_pwr_count, rst_state_count   : std_logic;
signal init_state           : sdram_state;
signal init_cmd_r           : std_logic_vector(3 downto 0);
signal init_ba_r            : std_logic_vector( (SDRAM_BANK_WIDTH - 1) downto 0);
signal init_addr_r          : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
begin


init_cmd <= init_cmd_r;
init_ba  <= init_ba_r;
init_addr <= init_addr_r;
init_comp <= '1' when init_state = INIT_DONE else '0';

process_pwr_wait : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        power_on_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if reset_pwr_count = '1' then
            power_on_count <= (others => '0');
        else
            power_on_count <= power_on_count + 1;
        end if;
    end if;
end process process_pwr_wait;

process_state_wait : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        wait_state_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if rst_state_count = '1' then
            wait_state_count <= (others => '0');
        elsif wait_state_count = to_unsigned(max_state_cnt, wait_state_count'length) then
            wait_state_count <= (others => '0');
        else
            wait_state_count <= wait_state_count + 1;
        end if;
    end if;
end process process_state_wait;

sdram_init_state_process: process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        init_state <= PWR_ON_WAIT;
        init_cmd_r <= CMD_NOP;
        init_ba_r  <= "11";
        init_addr_r <= (others => '1');
        reset_pwr_count <= '0';
        rst_state_count <= '1';
        refresh_count <= "0000";
    elsif rising_edge(core_clk) then
        case (init_state) is
            when PWR_ON_WAIT =>
                init_cmd_r <= CMD_NOP;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
                if power_on_count >= to_unsigned(pwr_on_wait_count, power_on_count'length) then
                    init_state <= PRECHARGE;
                    reset_pwr_count <= '1';
                    rst_state_count <= '0';
                else
                    init_state <= PWR_ON_WAIT;
                    reset_pwr_count <= '0';
                    rst_state_count <= '1';
                end if;
            when PRECHARGE =>
                init_cmd_r <= CMD_PRECHARGE;
                init_state <= WAIT_TRP;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
            when WAIT_TRP =>
                init_cmd_r <= CMD_NOP;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
                if wait_state_count >= to_unsigned(trp_wait_count, wait_state_count'length) then
                    init_state <= AUTOREFRESH;
                    reset_pwr_count <= '1';
                    rst_state_count <= '1';
                else
                    init_state <= WAIT_TRP;
                    reset_pwr_count <= '1';
                    rst_state_count <= '0';
                end if;    
            when AUTOREFRESH =>
                init_cmd_r <= CMD_AUTORFRSH;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
                reset_pwr_count <= '1';
                rst_state_count <= '0';
                init_state <= WAIT_TRFC;
            when WAIT_TRFC =>
                init_cmd_r <= CMD_NOP;
                if wait_state_count >= to_unsigned(trfc_wait_count, wait_state_count'length) then
                    if refresh_count >= to_unsigned(AUTO_REFRESH_CYCLE - 1, refresh_count'length) then
                        init_state <= LOAD_MODE;
                        reset_pwr_count <= '1';
                        rst_state_count <= '1';
                        refresh_count <= "0000";
                    else
                        refresh_count <= refresh_count + 1;
                        init_state <= AUTOREFRESH;
                        reset_pwr_count <= '1';
                        rst_state_count <= '1';
                     end if;
                else
                    init_state <= WAIT_TRFC;
                    reset_pwr_count <= '1';
                    rst_state_count <= '0';
                end if; 
            when LOAD_MODE =>
                init_cmd_r <= CMD_LOAD_MODE;
                init_ba_r  <= "11";
                init_addr_r <= LOAD_MODE_ADDR;
                reset_pwr_count <= '1';
                rst_state_count <= '0';
                init_state <= WAIT_TMRD;
            when WAIT_TMRD =>
                init_cmd_r <= CMD_NOP;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
                if wait_state_count >= to_unsigned(trmd_wait_count, wait_state_count'length) then
                    init_state <= INIT_DONE;
                    reset_pwr_count <= '1';
                    rst_state_count <= '0';
                else
                    init_state <= WAIT_TMRD;
                    reset_pwr_count <= '1';
                    rst_state_count <= '0';
                end if;
             when INIT_DONE =>
                init_state <= INIT_DONE;
                init_cmd_r <= CMD_NOP;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
                reset_pwr_count <= '1';
                rst_state_count <= '1';
             when others =>
                init_state <= PWR_ON_WAIT;
                init_cmd_r <= CMD_NOP;
                init_ba_r  <= "11";
                init_addr_r <= (others => '1');
                reset_pwr_count <= '0';
                rst_state_count <= '1';
             end case;
           end if; 
end process sdram_init_state_process;

end Behavioral;

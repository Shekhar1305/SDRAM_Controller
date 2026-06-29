----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/21/2026 03:43:33 PM
-- Design Name: 
-- Module Name: sdram_sref - Behavioral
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

entity sdram_sref is
 generic(
        SDRAM_ADDR_WIDTH    : natural := 12;
        SDRAM_BANK_WIDTH    : natural := 2;
        SDRAM_CORE_FREQ_MHZ : natural := 100;
        POWER_ON_WAIT_US    : natural := 150;
        TRP_WAIT_NS         : natural := 20;
        TRFC_WAIT_NS        : natural := 70;
        TXSR_WAIT_NS        : natural := 80;
        AUTO_REFRESH_CYCLE  : natural := 5;
        NUM_OF_SEQ_SREF     : natural := 4096
    );
    Port ( core_clk     : in STD_LOGIC;
           core_rst_n   : in STD_LOGIC;
           init_done    : in STD_LOGIC;
           sref_en      : in STD_LOGIC;
           sref_cmd     : out STD_LOGIC_VECTOR (3 downto 0);
           sref_ba      : out STD_LOGIC_VECTOR( (SDRAM_BANK_WIDTH - 1) downto 0);
           sref_addr    : out STD_LOGIC_VECTOR ((SDRAM_ADDR_WIDTH - 1) downto 0);
           sref_comp    : out STD_LOGIC;
           sref_cke     : out STD_LOGIC);
end sdram_sref;

architecture Behavioral of sdram_sref is
constant trfc_wait_count    : natural := calc_wait_count_ns(TRFC_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trp_wait_count     : natural := calc_wait_count_ns(TRP_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant txsr_wait_count    : natural := calc_wait_count_ns(TXSR_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant max_sr_state_cnt   : natural := max3(trfc_wait_count, trp_wait_count, txsr_wait_count);
signal wait_sr_state_count  : unsigned ((clog2(max_sr_state_cnt)) downto 0);
signal refresh_count        : unsigned ((clog2(NUM_OF_SEQ_SREF) - 1) downto 0);
signal rst_state_count      : std_logic;
signal sref_state           : sdram_state;
signal sref_cmd_r           : std_logic_vector(3 downto 0);
signal sref_ba_r            : std_logic_vector( (SDRAM_BANK_WIDTH - 1) downto 0);
signal sref_addr_r          : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal sref_comp_r          : std_logic;
signal sref_cke_r           : std_logic;
begin

sref_cmd <= sref_cmd_r;
sref_ba <= sref_ba_r;
sref_addr <= sref_addr_r;
sref_comp <= sref_comp_r;
sref_cke <= sref_cke_r;


process_sr_state_wait : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        wait_sr_state_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if rst_state_count = '1' then
            wait_sr_state_count <= (others => '0');
        elsif wait_sr_state_count = to_unsigned(max_sr_state_cnt, wait_sr_state_count'length) then
            wait_sr_state_count <= (others => '0');
        else
            wait_sr_state_count <= wait_sr_state_count + 1;
        end if;
    end if;
end process process_sr_state_wait;

process_sref_state_machine: process(core_clk, core_rst_n)
begin
if core_rst_n = '0' then
        sref_state <= IDLE;
        sref_cmd_r <= CMD_NOP;
        sref_ba_r  <= "11";
        sref_addr_r <= (others => '1');
        rst_state_count <= '1';
        sref_comp_r     <= '0';
        refresh_count <= (others => '0');
        sref_cke_r <= '1';
        
    elsif rising_edge(core_clk) then
        case (sref_state) is
            when IDLE =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                rst_state_count <= '1';
                sref_comp_r     <= '0';
                sref_cke_r <= '1';
                rst_state_count <= '1';
                if (init_done = '1') and  ( sref_en = '1') then
                    sref_state <= SR_PRECHARGE;
                else
                    sref_state <= IDLE;
                end if;
            when SR_PRECHARGE =>
                sref_cmd_r <= CMD_PRECHARGE;
                sref_state <= SR_WAIT_TRP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                rst_state_count <= '0';
                sref_comp_r     <= '0';
                sref_cke_r <= '1';
            when SR_WAIT_TRP =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                sref_comp_r     <= '0';
                sref_cke_r <= '1';
                if wait_sr_state_count >= to_unsigned(trp_wait_count, wait_sr_state_count'length) then
                    sref_state <= SR_ENTRY;
                    rst_state_count <= '1';
                else
                    sref_state <= SR_WAIT_TRP;
                    rst_state_count <= '0';
                end if;
                
            when SR_ENTRY =>
                sref_cmd_r <= CMD_AUTORFRSH;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                rst_state_count <= '0';
                sref_state <= SR_WAIT_TRFC_1;
                sref_comp_r     <= '0';
                sref_cke_r <= '0';
            when SR_WAIT_TRFC_1 =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                sref_comp_r     <= '0';
                sref_cke_r <= '0';
                if wait_sr_state_count >= to_unsigned(trfc_wait_count, wait_sr_state_count'length) then
                    sref_state <= SR_WAIT;
                    rst_state_count <= '1';
                else
                    sref_state <= SR_WAIT_TRFC_1;
                    rst_state_count <= '0';
                end if; 
             when SR_WAIT =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                rst_state_count <= '1';
                sref_comp_r     <= '0';
                sref_cke_r <= '0';
                if sref_en = '0' then
                    sref_state <= SR_POST_REFRESH;
                else
                    sref_state <= SR_WAIT;
                end if;
             when SR_POST_REFRESH =>
                sref_cmd_r <= CMD_AUTORFRSH;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                rst_state_count <= '0';
                sref_state <= SR_WAIT_TRFC_2;
                sref_comp_r     <= '0';
                sref_cke_r <= '1';
             when SR_WAIT_TRFC_2 =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                sref_cke_r <= '1';
                sref_comp_r     <= '0';
                if wait_sr_state_count >= to_unsigned(trfc_wait_count, wait_sr_state_count'length) then
                    if refresh_count >= to_unsigned(NUM_OF_SEQ_SREF - 1, refresh_count'length) then
                        sref_state <= SR_WAIT_TSXR;
                        rst_state_count <= '1';
                        refresh_count <= (others => '0');
                    else
                        refresh_count <= refresh_count + 1;
                        sref_state <= SR_POST_REFRESH;
                        rst_state_count <= '1';
                     end if;
                else
                    sref_state <= SR_WAIT_TRFC_2;
                    rst_state_count <= '0';
                end if; 
             when SR_WAIT_TSXR =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                sref_cke_r <= '1';
                sref_comp_r <= '0';
                rst_state_count <= '0';
                sref_state <= SR_EXIT;
             when SR_EXIT =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                sref_cke_r <= '1';
                sref_comp_r <= '0';
                if wait_sr_state_count >= to_unsigned(txsr_wait_count, wait_sr_state_count'length) then
                    sref_state <= SR_FINISH;
                    rst_state_count <= '1';
                else
                    sref_state <= SR_EXIT;
                    rst_state_count <= '0';
                end if;
             when SR_FINISH =>
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                rst_state_count <= '0';
                sref_comp_r     <= '1';
                sref_state <= IDLE;
             when others =>
                sref_state <= IDLE;
                sref_cmd_r <= CMD_NOP;
                sref_ba_r  <= "11";
                sref_addr_r <= (others => '1');
                sref_comp_r     <= '0';
                rst_state_count <= '1';
             end case;
           end if; 
end process process_sref_state_machine;


end Behavioral;

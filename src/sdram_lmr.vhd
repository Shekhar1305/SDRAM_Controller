----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/22/2026 10:49:15 AM
-- Design Name: 
-- Module Name: sdram_lmr - Behavioral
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

entity sdram_lmr is
generic(
        SDRAM_ADDR_WIDTH    : natural := 12;
        SDRAM_BANK_WIDTH    : natural := 2;
        SDRAM_CORE_FREQ_MHZ : natural := 100;
        POWER_ON_WAIT_US    : natural := 150;
        TRP_WAIT_NS         : natural := 20;
        TRFC_WAIT_NS        : natural := 70;
        TXSR_WAIT_NS        : natural := 80;
        TRMD_WAIT_NS        : natural := 20;
        AUTO_REFRESH_CYCLE  : natural := 5;
        NUM_OF_SEQ_SREF     : natural := 4096
    );
    Port ( core_clk     : in STD_LOGIC;
           core_rst_n   : in STD_LOGIC;
           init_done    : in STD_LOGIC;
           burst_len    : in STD_LOGIC_VECTOR(2 downto 0);
           cas_lat      : in STD_LOGIC_VECTOR(2 downto 0);
           burst_type   : in STD_LOGIC;
           op_mode      : in STD_LOGIC_VECTOR(1 downto 0);
           wr_burst_mode: in STD_LOGIC;
           lmr_en      : in STD_LOGIC;
           lmr_cmd     : out STD_LOGIC_VECTOR (3 downto 0);
           lmr_ba      : out STD_LOGIC_VECTOR( (SDRAM_BANK_WIDTH - 1) downto 0);
           lmr_addr    : out STD_LOGIC_VECTOR ((SDRAM_ADDR_WIDTH - 1) downto 0);
           lmr_comp    : out STD_LOGIC;
           lmr_cke     : out STD_LOGIC);
end sdram_lmr;

architecture Behavioral of sdram_lmr is
constant tmrd_wait_count        : natural := calc_wait_count_ns(TRMD_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trp_wait_count         : natural := calc_wait_count_ns(TRP_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant max_lmr_state_cnt      : natural := max2(tmrd_wait_count, trp_wait_count);
signal wait_lmr_state_count     : unsigned ((clog2(max_lmr_state_cnt)) downto 0);
signal rst_state_count          : std_logic;
signal lmr_state                : sdram_state;
signal lmr_cmd_r                : std_logic_vector(3 downto 0);
signal lmr_ba_r                 : std_logic_vector( (SDRAM_BANK_WIDTH - 1) downto 0);
signal lmr_addr_r               : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal lmr_comp_r               : std_logic;
signal lmr_cke_r                : std_logic;
begin
lmr_cke <= '1';
lmr_cmd <= lmr_cmd_r;
lmr_ba  <= lmr_ba_r;
lmr_addr <= lmr_addr_r;
lmr_comp <= lmr_comp_r;

process_lmr_state_wait : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        wait_lmr_state_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if rst_state_count = '1' then
            wait_lmr_state_count <= (others => '0');
        elsif wait_lmr_state_count = to_unsigned(max_lmr_state_cnt, wait_lmr_state_count'length) then
            wait_lmr_state_count <= (others => '0');
        else
            wait_lmr_state_count <= wait_lmr_state_count + 1;
        end if;
    end if;
end process process_lmr_state_wait;

process_sref_state_machine: process(core_clk, core_rst_n)
begin
if core_rst_n = '0' then
        lmr_state <= IDLE;
        lmr_cmd_r <= CMD_NOP;
        lmr_ba_r  <= (others => '1');
        lmr_addr_r <= (others => '1');
        rst_state_count <= '1';
        lmr_comp_r     <= '0';
        
    elsif rising_edge(core_clk) then
        case (lmr_state) is
            when IDLE =>
                lmr_cmd_r <= CMD_NOP;
                lmr_ba_r  <= (others => '1');
                lmr_addr_r <= (others => '1');
                rst_state_count <= '1';
                lmr_comp_r     <= '0';
                rst_state_count <= '1';
                if (init_done = '1') and  ( lmr_en = '1') then
                    lmr_state <= LMR_PRECHARGE;
                    
                else
                    lmr_state <= IDLE;
                    
                end if;
            when LMR_PRECHARGE =>
                lmr_cmd_r <= CMD_PRECHARGE;
                lmr_state <= LMR_WAIT_TRP;
                lmr_addr_r <= (others => '1');
                lmr_ba_r  <= (others => '1');
                rst_state_count <= '0';
                lmr_comp_r     <= '0';
            when LMR_WAIT_TRP =>
                lmr_cmd_r <= CMD_NOP;
                lmr_addr_r <= (others => '1');
                rst_state_count <= '0';
                lmr_ba_r  <= (others => '1');
                lmr_comp_r     <= '0';
                lmr_addr_r <= std_logic_vector(
                 resize(
                     unsigned(
                         wr_burst_mode &
                         op_mode &
                         cas_lat &
                         burst_type &
                         burst_len
                     ),
                     lmr_addr_r'length
                 )
              );
                if wait_lmr_state_count >= to_unsigned(trp_wait_count, wait_lmr_state_count'length) then
                    lmr_state <= LMR_LOAD_MODE;
                    rst_state_count <= '1';
                else
                    lmr_state <= LMR_WAIT_TRP;
                    rst_state_count <= '0';
                end if;
                
            when LMR_LOAD_MODE =>
                lmr_cmd_r <= CMD_LOAD_MODE;
                rst_state_count <= '0';
                lmr_comp_r     <= '0';
                lmr_ba_r  <= (others => '1');
                lmr_state <= LMR_WAIT_TMRD;
             when LMR_WAIT_TMRD =>
                lmr_cmd_r <= CMD_NOP;
                lmr_ba_r  <= (others => '1');
                lmr_addr_r <= (others => '1');
                lmr_comp_r     <= '0';
                if wait_lmr_state_count >= to_unsigned(tmrd_wait_count, wait_lmr_state_count'length) then
                    lmr_state <= ACT;
                    rst_state_count <= '0';
                else
                    lmr_state <= LMR_WAIT_TMRD;
                    rst_state_count <= '0';
                end if;
             when ACT =>
                lmr_cmd_r <= CMD_NOP;
                lmr_addr_r <= (others => '1');
                rst_state_count <= '1';
                lmr_comp_r     <= '1';
                lmr_ba_r  <= (others => '1');
                lmr_state <= IDLE;
             when others =>
                lmr_cmd_r <= CMD_NOP;
                lmr_addr_r <= (others => '1');
                rst_state_count <= '1';
                lmr_comp_r     <= '0';
                lmr_ba_r  <= (others => '1');
                lmr_state <= IDLE;
             end case;
           end if; 
end process process_sref_state_machine;

end Behavioral;


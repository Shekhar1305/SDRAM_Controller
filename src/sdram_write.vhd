----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/25/2026 03:10:23 PM
-- Design Name: 
-- Module Name: sdram_write - Behavioral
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

entity sdram_write is
generic(
        SDRAM_ADDR_WIDTH    : natural := 12;
        SDRAM_BANK_WIDTH    : natural := 2;
        SDRAM_ROW_WIDTH     : natural := 12;
        SDRAM_COLUMN_WIDTH  : natural := 8;
        SDRAM_DATA_WIDTH    : natural := 16;
        SDRAM_WR_BURST_LEN  : natural := 10;
        SDRAM_CORE_FREQ_MHZ : natural := 100;
        POWER_ON_WAIT_US    : natural := 150;
        TRCD_WAIT_NS        : natural := 20;
        TWR_WAIT_NS         : natural := 20;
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
           wr_burst_len : in STD_LOGIC_VECTOR( (SDRAM_WR_BURST_LEN - 1) downto 0);
           wr_row_in    : in STD_LOGIC_VECTOR( (SDRAM_ROW_WIDTH - 1) downto 0);
           wr_column_in : in STD_LOGIC_VECTOR( (SDRAM_COLUMN_WIDTH - 1) downto 0);
           wr_ba_in     : in STD_LOGIC_VECTOR( (SDRAM_BANK_WIDTH - 1) downto 0);
           cmd_burst_len: in STD_LOGIC_VECTOR(2 downto 0);
           auto_prechrg : in STD_LOGIC;
           wr_wait      : in STD_LOGIC;
           wr_data_in   : in STD_LOGIC_VECTOR( (SDRAM_DATA_WIDTH - 1) downto 0);
           wr_dqm_in    : in STD_LOGIC;
           wr_en        : in STD_LOGIC;
           wr_busy      : out STD_LOGIC;
           wr_cmd       : out STD_LOGIC_VECTOR (3 downto 0);
           wr_ba        : out STD_LOGIC_VECTOR (1 downto 0);
           wr_addr      : out STD_LOGIC_VECTOR ((SDRAM_ADDR_WIDTH - 1) downto 0);
           wr_comp      : out STD_LOGIC;
           wr_cke       : out STD_LOGIC;
           wr_dqm_out   : out STD_LOGIC;
           wr_error     : out STD_LOGIC;
           wr_data_out  : out STD_LOGIC_VECTOR( (SDRAM_DATA_WIDTH - 1) downto 0)
           );
end sdram_write;

architecture Behavioral of sdram_write is
constant trfc_wait_count        : natural := calc_wait_count_ns(TRFC_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trp_wait_count         : natural := calc_wait_count_ns(TRP_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trcd_wait_count        : natural := calc_wait_count_ns(TRCD_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant twr_wait_count         : natural := calc_wait_count_ns(TWR_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant max_count_1            : natural := max3(trfc_wait_count, trp_wait_count, trcd_wait_count);
constant max_wait_state_final   : natural := max2(max_count_1, twr_wait_count);
signal wait_wr_state_count      : unsigned ((max_wait_state_final) downto 0);
signal burst_count              : unsigned ((SDRAM_WR_BURST_LEN - 1) downto 0);
signal rst_state_count          : std_logic;
signal rst_burst_count          : std_logic;
signal wr_state                 : sdram_state;
signal wr_cmd_r                 : std_logic_vector(3 downto 0);
signal wr_ba_r                  : std_logic_vector( (SDRAM_BANK_WIDTH - 1) downto 0);
signal wr_addr_r                : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal wr_comp_r                : std_logic;
signal wr_dqm_out_r             : std_logic;
signal wr_busy_r                : std_logic;
signal wr_addr_auto_pre         : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal error_reg_flag           : std_logic;
begin

wr_busy <= wr_busy_r;
wr_cmd  <= wr_cmd_r;
wr_ba   <= wr_ba_r;
wr_addr <= wr_addr_r;
wr_comp <= wr_comp_r;
wr_dqm_out <= wr_dqm_out_r;
wr_cke  <= '1';
wr_data_out <= wr_data_in when wr_dqm_in = '0' else (others => 'Z');

wr_error <= '1' when ((wr_comp_r = '1') and (error_reg_flag = '1')) else '0';

process_wr_state_wait : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        wait_wr_state_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if rst_state_count = '1' then
            wait_wr_state_count <= (others => '0');
        elsif wait_wr_state_count >= to_unsigned(max_wait_state_final, wait_wr_state_count'length) then
            wait_wr_state_count <= (others => '0');
        else
            wait_wr_state_count <= wait_wr_state_count + 1;
        end if;
    end if;
end process process_wr_state_wait;

process_wr_burst_count : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        burst_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if rst_burst_count = '1' then
            burst_count <= (others => '0');
        else
            burst_count <= burst_count + 1;
        end if;
    end if;
end process process_wr_burst_count;

process_wr_state_machine: process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
            wr_state <= IDLE;
            wr_cmd_r <= CMD_NOP;
            wr_ba_r  <= (others => '1');
            wr_addr_r <= (others => '1');
            rst_state_count <= '1';
            rst_burst_count <= '1';
            wr_comp_r     <= '0';
            wr_busy_r     <= '1';
            wr_dqm_out_r  <= '0';
            wr_addr_auto_pre <= (others => '0');
            error_reg_flag <= '0';
    elsif rising_edge(core_clk) then
        wr_dqm_out_r  <= wr_dqm_in;
        wr_addr_auto_pre(10) <= auto_prechrg;
        case wr_state is
            when IDLE =>
                wr_cmd_r <= CMD_NOP;
                wr_ba_r  <= (others => '1');
                wr_addr_r <= (others => '1');
                rst_state_count <= '1';
                rst_burst_count <= '1';
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                error_reg_flag <= '0';
                if (init_done = '1') and (wr_en = '1') then
                    wr_state <= WR_ACTIVE;
                else
                    wr_state <= IDLE;
                end if;
            when WR_ACTIVE =>
                wr_cmd_r <= CMD_ACTIVE;
                wr_addr_r <= wr_row_in;
                wr_ba_r   <= wr_ba_in;
                rst_state_count <= '0';
                rst_burst_count <= '1';
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                wr_state <= WR_WAIT_ACTIVE;
            when WR_WAIT_ACTIVE =>
                wr_cmd_r <= CMD_NOP;
                wr_addr_r <= (others => '1');
                wr_ba_r   <= (others => '1');
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                rst_burst_count <= '1';
                if wait_wr_state_count >= to_unsigned(trcd_wait_count, wait_wr_state_count'length) then
                    wr_state <= WR_START_WRITE;
                    rst_state_count <= '1';
                else
                    wr_state <= WR_WAIT_ACTIVE;
                    rst_state_count <= '0';
                end if;
             when WR_START_WRITE =>
                wr_cmd_r <= CMD_WRITE;
                wr_addr_r <= std_logic_vector(
                     resize(
                         unsigned(
                             auto_prechrg &
                             wr_column_in
                         ),
                         wr_addr_r'length
                     )
                    ) or wr_addr_auto_pre;
                rst_state_count <= '1';
                rst_burst_count <= '0';
                wr_ba_r   <= wr_ba_in;
                wr_comp_r     <= '0';
                wr_busy_r     <= '0';
                if cmd_burst_len = "111" then
                    wr_state <= WR_WRITING_TERM;
                else 
                    wr_state <= WR_WRITING;
                end if;
             when WR_WRITING =>
                wr_comp_r     <= '0';
                wr_cmd_r      <= CMD_NOP;
                if wr_wait = '1' then
                    wr_cmd_r <= CMD_BURST_TERM;
                    error_reg_flag <= '1';
                    wr_busy_r     <= '1';
                    if auto_prechrg = '1' then
                        wr_state <= WAIT_WR_REC_DEL;
                        rst_state_count <= '0'; 
                        rst_burst_count <= '1';
                    else
                        wr_state <= WAIT_TWR;
                        rst_state_count <= '0'; 
                        rst_burst_count <= '1';
                    end if;
                elsif burst_count >= unsigned(wr_burst_len)- 1 then
                    wr_busy_r     <= '1';
                    if auto_prechrg = '1' then
                        wr_state <= WAIT_WR_REC_DEL;
                        rst_state_count <= '0'; 
                        rst_burst_count <= '1';
                    else
                        wr_state <= WAIT_TWR;
                        rst_state_count <= '0'; 
                        rst_burst_count <= '1';
                    end if;
                else
                    wr_state <= WR_WRITING;
                    rst_state_count <= '1';
                    rst_burst_count <= '0';
                    wr_busy_r     <= '0';
                end if;
              when WR_WRITING_TERM =>
                wr_comp_r     <= '0';
                if wr_wait = '1' then
                    wr_cmd_r <= CMD_BURST_TERM;
                    wr_busy_r     <= '1';
                    error_reg_flag <= '1';
                    if auto_prechrg = '1' then
                        wr_state <= WAIT_WR_REC_DEL;
                        rst_state_count <= '0'; 
                        rst_burst_count <= '1';
                    else
                        wr_state <= WAIT_TWR;
                        rst_state_count <= '1';
                        rst_burst_count <= '0'; 
                    end if;
                elsif burst_count >= unsigned(wr_burst_len)- 1 then
                    wr_busy_r     <= '1';
                    wr_cmd_r <= CMD_BURST_TERM;
                    if auto_prechrg = '1' then
                        wr_state <= WAIT_WR_REC_DEL;
                        rst_state_count <= '0'; 
                        rst_burst_count <= '1';
                    else
                        wr_state <= WAIT_TWR;
                        rst_state_count <= '1';
                        rst_burst_count <= '0'; 
                    end if;
                else
                    wr_cmd_r <= CMD_NOP;
                    wr_state <= WR_WRITING_TERM;
                    rst_state_count <= '1';
                    rst_burst_count <= '0';
                    wr_busy_r     <= '0';
                end if;
             when WAIT_TWR =>
                wr_cmd_r <= CMD_NOP;
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                rst_burst_count <= '1';
                if wait_wr_state_count >= to_unsigned(twr_wait_count, wait_wr_state_count'length) then
                    wr_state <= WR_PRECHARGE;
                    rst_state_count <= '1';
                else
                    wr_state <= WAIT_TWR;
                    rst_state_count <= '0';
                end if;
             when WR_PRECHARGE =>
                wr_cmd_r <= CMD_PRECHARGE;
                wr_ba_r  <= (others => '1');
                wr_addr_r <= (others => '1');
                rst_state_count <= '0';
                rst_burst_count <= '1';
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                wr_state <= WR_WAIT_TRP;
             when WR_WAIT_TRP =>
                wr_cmd_r <= CMD_NOP;
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                rst_burst_count <= '1';
                if wait_wr_state_count >= to_unsigned(trp_wait_count, wait_wr_state_count'length) then
                    wr_state <= WR_COMPLETE;
                    rst_state_count <= '1';
                else
                    wr_state <= WR_WAIT_TRP;
                    rst_state_count <= '0';
                end if;
             when WAIT_WR_REC_DEL =>
                wr_cmd_r <= CMD_NOP;
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                rst_burst_count <= '1';
                if wait_wr_state_count >= to_unsigned(trp_wait_count + twr_wait_count, wait_wr_state_count'length) then
                    wr_state <= WR_COMPLETE;
                    rst_state_count <= '1';
                else
                    wr_state <= WAIT_WR_REC_DEL;
                    rst_state_count <= '0';
                end if;
             when WR_COMPLETE =>
                wr_cmd_r <= CMD_NOP;
                wr_comp_r <= '1';
                wr_busy_r <= '1';
                wr_state <= IDLE;
                rst_state_count <= '1';
                rst_burst_count <= '1';
             when others =>
                wr_cmd_r <= CMD_NOP;
                wr_ba_r  <= (others => '1');
                wr_addr_r <= (others => '1');
                rst_state_count <= '1';
                rst_burst_count <= '1';
                wr_comp_r     <= '0';
                wr_busy_r     <= '1';
                wr_state <= IDLE;
             end case;
      end if;
end process process_wr_state_machine;
end Behavioral;

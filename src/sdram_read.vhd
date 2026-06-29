----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/26/2026 02:28:15 PM
-- Design Name: 
-- Module Name: sdram_read - Behavioral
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

entity sdram_read is
generic(
        SDRAM_ADDR_WIDTH    : natural := 12;
        SDRAM_BANK_WIDTH    : natural := 2;
        SDRAM_ROW_WIDTH     : natural := 12;
        SDRAM_COLUMN_WIDTH  : natural := 8;
        SDRAM_DATA_WIDTH    : natural := 16;
        SDRAM_BURST_LEN     : natural := 10;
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
           rd_burst_len : in STD_LOGIC_VECTOR( (SDRAM_BURST_LEN - 1) downto 0);
           rd_row_in    : in STD_LOGIC_VECTOR( (SDRAM_ROW_WIDTH - 1) downto 0);
           rd_column_in : in STD_LOGIC_VECTOR( (SDRAM_COLUMN_WIDTH - 1) downto 0);
           rd_ba_in     : in STD_LOGIC_VECTOR( (SDRAM_BANK_WIDTH - 1) downto 0);
           cmd_burst_len: in STD_LOGIC_VECTOR(2 downto 0);
           cas_lat      : in STD_LOGIC_VECTOR(2 downto 0);
           auto_prechrg : in STD_LOGIC;
           rd_wait      : in STD_LOGIC;
           rd_data_in   : in STD_LOGIC_VECTOR( (SDRAM_DATA_WIDTH - 1) downto 0);
           rd_dqm_in    : in STD_LOGIC;
           rd_en        : in STD_LOGIC;
           rd_data_valid: out STD_LOGIC;
           rd_cmd       : out STD_LOGIC_VECTOR (3 downto 0);
           rd_ba        : out STD_LOGIC_VECTOR (1 downto 0);
           rd_addr      : out STD_LOGIC_VECTOR ((SDRAM_ADDR_WIDTH - 1) downto 0);
           rd_comp      : out STD_LOGIC;
           rd_cke       : out STD_LOGIC;
           rd_dqm_out   : out STD_LOGIC;
           rd_error     : out STD_LOGIC;
           rd_data_out  : out STD_LOGIC_VECTOR( (SDRAM_DATA_WIDTH - 1) downto 0)
           );
end sdram_read;

architecture Behavioral of sdram_read is
constant trfc_wait_count        : natural := calc_wait_count_ns(TRFC_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trp_wait_count         : natural := calc_wait_count_ns(TRP_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trcd_wait_count        : natural := calc_wait_count_ns(TRCD_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant twr_wait_count         : natural := calc_wait_count_ns(TWR_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant max_count_1            : natural := max3(trfc_wait_count, trp_wait_count, trcd_wait_count);
constant max_wait_state_final   : natural := max2(max_count_1, twr_wait_count);
signal wait_rd_state_count      : unsigned ((max_wait_state_final) downto 0);
signal burst_count              : unsigned ((SDRAM_BURST_LEN - 1) downto 0);
signal rst_state_count          : std_logic;
signal rst_burst_count          : std_logic;
signal rd_state                 : sdram_state;
signal rd_cmd_r                 : std_logic_vector(3 downto 0);
signal rd_ba_r                  : std_logic_vector( (SDRAM_BANK_WIDTH - 1) downto 0);
signal rd_addr_r                : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal rd_comp_r                : std_logic;
signal rd_dqm_out_r             : std_logic;
signal rd_addr_auto_pre         : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal rd_flag                  : std_logic;
signal rd_error_flag            : std_logic;
type rd_valid_state is          (VALID_START, VALID_END);
signal rd_valid_sm              : rd_valid_state;
begin

rd_data_valid <= rd_flag;
rd_cmd <= rd_cmd_r;
rd_ba  <= rd_ba_r;
rd_addr <= rd_addr_r;
rd_comp <= rd_comp_r;
rd_dqm_out <= rd_dqm_out_r;
rd_cke     <= '1';
rd_data_out <= rd_data_in;
rd_error <= '1' when ((rd_comp_r = '1') and (rd_error_flag = '1')) else '0';
process_rd_valid_sm: process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        rd_valid_sm <= VALID_START;
        rd_flag <= '0';
    elsif rising_edge(core_clk) then
        case rd_valid_sm is
            when VALID_START => 
                if (rd_state = RD_READING) or (rd_state = RD_READ_TERM) then
                    rd_valid_sm <= VALID_END;
                    rd_flag <= '1';
                else 
                    rd_flag <= '0';
                    rd_valid_sm <= VALID_START;
                end if;
            when VALID_END =>
                if burst_count >= unsigned(rd_burst_len) - 1 then
                    rd_flag <= '0';
                    rd_valid_sm <= VALID_START;
                else
                    rd_valid_sm <= VALID_END;
                    rd_flag <= '1';
                end if;
           end case;
    end if;
end process process_rd_valid_sm;

process_rd_state_wait : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        wait_rd_state_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if rst_state_count = '1' then
            wait_rd_state_count <= (others => '0');
        elsif wait_rd_state_count >= to_unsigned(max_wait_state_final, wait_rd_state_count'length) then
            wait_rd_state_count <= (others => '0');
        else
            wait_rd_state_count <= wait_rd_state_count + 1;
        end if;
    end if;
end process process_rd_state_wait;

process_rd_burst_count : process(core_clk, core_rst_n)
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
end process process_rd_burst_count;

process_rd_state_machine: process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
            rd_state <= IDLE;
            rd_cmd_r <= CMD_NOP;
            rd_ba_r  <= (others => '1');
            rd_addr_r <= (others => '1');
            rst_state_count <= '1';
            rst_burst_count <= '1';
            rd_comp_r     <= '0';
            rd_dqm_out_r  <= '0';
            rd_addr_auto_pre <= (others => '0');
            rd_error_flag <= '0';
    elsif rising_edge(core_clk) then
        rd_dqm_out_r  <= rd_dqm_in;
        rd_addr_auto_pre(10) <= auto_prechrg;
        case rd_state is
            when IDLE =>
                rd_cmd_r <= CMD_NOP;
                rd_ba_r  <= (others => '1');
                rd_addr_r <= (others => '1');
                rst_state_count <= '1';
                rst_burst_count <= '1';
                rd_comp_r     <= '0';
                rd_error_flag <= '0';
                if (init_done = '1') and (rd_en = '1') then
                    rd_state <= RD_ACTIVE;
                else
                    rd_state <= IDLE;
                end if;
            when RD_ACTIVE =>
                rd_cmd_r <= CMD_ACTIVE;
                rd_addr_r <= rd_row_in;
                rd_ba_r   <= rd_ba_in;
                rst_state_count <= '0';
                rst_burst_count <= '1';
                rd_comp_r     <= '0';
                rd_state <= RD_WAIT_ACTIVE;
            when RD_WAIT_ACTIVE =>
                rd_cmd_r <= CMD_NOP;
                rd_addr_r <= (others => '1');
                rd_ba_r   <= (others => '1');
                rd_comp_r     <= '0';
                rst_burst_count <= '1';
                if wait_rd_state_count >= to_unsigned(trcd_wait_count, wait_rd_state_count'length) then
                    rd_state <= RD_START_READ;
                    rst_state_count <= '1';
                else
                    rd_state <= RD_WAIT_ACTIVE;
                    rst_state_count <= '0';
                end if;
             when RD_START_READ =>
                rd_cmd_r <= CMD_READ;
                rd_addr_r <= std_logic_vector(
                     resize(
                         unsigned(
                             auto_prechrg &
                             rd_column_in
                         ),
                         rd_addr_r'length
                     )
                    ) or rd_addr_auto_pre;
                rst_state_count <= '0';
                rst_burst_count <= '1';
                rd_ba_r   <= rd_ba_in;
                rd_comp_r     <= '0';
                rd_state <= RD_CAS_WAIT;
             when RD_CAS_WAIT =>
                rd_cmd_r <= CMD_NOP;
                rd_comp_r     <= '0';
                if wait_rd_state_count >= (unsigned(cas_lat)- 1) then
                    rst_burst_count <= '0';
                    rst_state_count <= '1';
                    if cmd_burst_len = "111" then
                        rd_state <= RD_READ_TERM;
                    else 
                        rd_state <= RD_READING;
                    end if;   
                else
                    rd_state <= RD_CAS_WAIT;
                    rst_burst_count <= '1';
                    rst_state_count <= '0';
                end if;
             when RD_READING =>
                rd_comp_r     <= '0';
                rd_cmd_r <= CMD_NOP;
                rst_burst_count <= '0';
                if rd_wait = '1' then
                    rd_cmd_r <= CMD_BURST_TERM;
                    rd_error_flag <= '1';
                    if auto_prechrg = '1' then
                        rd_state <= RD_WR_REC_DEL; 
                        
                    else
                        rd_state <= RD_TWR;
                    end if;
                elsif burst_count >= (unsigned(rd_burst_len)- (to_unsigned(trp_wait_count + twr_wait_count, burst_count'length))) then
                    if auto_prechrg = '1' then
                        rd_state <= RD_WR_REC_DEL;
                        rst_state_count <= '0'; 
                        
                    else
                        rd_state <= RD_TWR;
                        rst_state_count <= '0'; 
                    end if;
                else
                    rd_state <= RD_READING;
                    rst_state_count <= '1';
                    
                end if;
              when RD_READ_TERM =>
                rd_comp_r     <= '0';
                rst_burst_count <= '0';
                if rd_wait = '1' then
                    rd_cmd_r <= CMD_BURST_TERM;
                    rd_error_flag <= '1';
                    if auto_prechrg = '1' then
                        rd_state <= RD_WR_REC_DEL; 
                        
                    else
                        rd_state <= RD_TWR;
                    end if;
                elsif burst_count >= (unsigned(rd_burst_len)- (to_unsigned(trp_wait_count + twr_wait_count, burst_count'length))) then
                    rd_cmd_r <= CMD_BURST_TERM;
                    rst_state_count <= '0';
                    if auto_prechrg = '1' then
                        rd_state <= RD_WR_REC_DEL; 
                        
                    else
                        rd_state <= RD_TWR;
                    end if;
                else
                    rd_cmd_r <= CMD_NOP;
                    rd_state <= RD_READ_TERM;
                    rst_state_count <= '1';
                end if;
             when RD_TWR =>
                rd_cmd_r <= CMD_NOP;
                rd_comp_r     <= '0';
                rst_burst_count <= '0';
                if wait_rd_state_count >= to_unsigned(twr_wait_count, wait_rd_state_count'length) then
                    rd_state <= RD_PRECHARGE;
                    rst_state_count <= '1';
                else
                    rd_state <= RD_TWR;
                    rst_state_count <= '0';
                end if;
             when RD_PRECHARGE =>
                rd_cmd_r <= CMD_PRECHARGE;
                rd_ba_r  <= (others => '1');
                rd_addr_r <= (others => '1');
                rst_state_count <= '0';
                rst_burst_count <= '0';
                rd_comp_r     <= '0';
                rd_state <= RD_WAIT_TRP;
             when RD_WAIT_TRP =>
                rd_cmd_r <= CMD_NOP;
                rd_comp_r     <= '0';
                rst_burst_count <= '0';
                if wait_rd_state_count >= to_unsigned(trp_wait_count, wait_rd_state_count'length) then
                    rd_state <= RD_COMPLETE;
                    rst_state_count <= '1';
                else
                    rd_state <= RD_WAIT_TRP;
                    rst_state_count <= '0';
                end if;
             when RD_WR_REC_DEL =>
                rd_cmd_r <= CMD_NOP;
                rd_comp_r     <= '0';
                rst_burst_count <= '0';
                if wait_rd_state_count >= to_unsigned(trp_wait_count + twr_wait_count, wait_rd_state_count'length) then
                    rd_state <= RD_COMPLETE;
                    rst_state_count <= '1';
                else
                    rd_state <= RD_WR_REC_DEL;
                    rst_state_count <= '0';
                end if;
             when RD_COMPLETE =>
                rd_cmd_r <= CMD_NOP;
                rd_comp_r <= '1';
                rd_state <= IDLE;
                rst_state_count <= '1';
                rst_burst_count <= '1';
             when others =>
                rd_cmd_r <= CMD_NOP;
                rd_ba_r  <= (others => '1');
                rd_addr_r <= (others => '1');
                rst_state_count <= '1';
                rst_burst_count <= '1';
                rd_comp_r     <= '0';
                rd_state <= IDLE;
             end case;
      end if;
end process process_rd_state_machine;
end Behavioral;

----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/21/2026 01:42:21 PM
-- Design Name: 
-- Module Name: sdram_aref_gen - Behavioral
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

entity sdram_aref_gen is
   generic(
        SDRAM_ADDR_WIDTH    : natural := 12;
        SDRAM_BANK_WIDTH    : natural := 2;
        SDRAM_CORE_FREQ_MHZ : natural := 100;
        TRP_WAIT_NS         : natural := 20;
        TRFC_WAIT_NS        : natural := 70;
        AREF_COUNT_MAX      : natural := 1540;
        NUM_OF_SEQ_AREF     : natural := 2
    );
    Port ( core_clk     : in STD_LOGIC;
           core_rst_n   : in STD_LOGIC;
           init_done    : in STD_LOGIC;
           ar_en        : in STD_LOGIC;
           ar_cmd     : out STD_LOGIC_VECTOR (3 downto 0);
           ar_ba      : out STD_LOGIC_VECTOR( (SDRAM_BANK_WIDTH - 1) downto 0);
           ar_addr    : out STD_LOGIC_VECTOR ((SDRAM_ADDR_WIDTH - 1) downto 0);
           ar_comp    : out STD_LOGIC;
           ar_req     : out STD_LOGIC);
end sdram_aref_gen;

architecture Behavioral of sdram_aref_gen is
constant trfc_wait_count    : natural := calc_wait_count_ns(TRFC_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant trp_wait_count     : natural := calc_wait_count_ns(TRP_WAIT_NS, SDRAM_CORE_FREQ_MHZ);
constant max_state_cnt      : natural := max2(trfc_wait_count, trp_wait_count);
signal aref_count           : unsigned ((clog2(AREF_COUNT_MAX) - 1) downto 0);
signal wait_state_count     : unsigned ((clog2(max_state_cnt) - 1) downto 0);
signal refresh_count        : unsigned (3 downto 0);
signal rst_state_count   : std_logic;
signal ar_state             : sdram_state;
signal ar_cmd_r           : std_logic_vector(3 downto 0);
signal ar_ba_r            : std_logic_vector( (SDRAM_BANK_WIDTH - 1) downto 0);
signal ar_addr_r          : std_logic_vector((SDRAM_ADDR_WIDTH - 1) downto 0);
signal ar_comp_r, ar_req_r  : std_logic;
signal ar_req_ack           : std_logic;
begin

ar_req_ack <= '1' when ar_state = PRECHARGE else '0';


ar_cmd <= ar_cmd_r;
ar_ba  <= ar_ba_r;
ar_addr <= ar_addr_r;
ar_comp <= ar_comp_r;
ar_req <= ar_req_r;
process_ar_count : process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        aref_count <= (others => '0');
    elsif rising_edge(core_clk) then
        if aref_count >= to_unsigned(AREF_COUNT_MAX, aref_count'length) then
           aref_count <= (others => '0');
        elsif (init_done = '1') then 
            aref_count <= aref_count + 1;
        end if;
    end if;
end process process_ar_count;

process_ar_req_gen: process(core_clk, core_rst_n)
begin
    if core_rst_n = '0' then
        ar_req_r <= '0';
    elsif rising_edge(core_clk) then
        if aref_count = to_unsigned(AREF_COUNT_MAX-1, aref_count'length) then
           ar_req_r <= '1';
        elsif (ar_req_ack = '1') then 
           ar_req_r <= '0';
        end if;
    end if;
end process process_ar_req_gen;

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

process_ar_state_machine: process(core_clk, core_rst_n)
begin
if core_rst_n = '0' then
        ar_state <= IDLE;
        ar_cmd_r <= CMD_NOP;
        ar_ba_r  <= "11";
        ar_addr_r <= (others => '1');
        rst_state_count <= '1';
        ar_comp_r     <= '0';
        refresh_count <= "0000";
    elsif rising_edge(core_clk) then
        case (ar_state) is
            when IDLE =>
                ar_cmd_r <= CMD_NOP;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                ar_comp_r     <= '0';
                rst_state_count <= '1';
                if (init_done = '1') and  ( ar_en = '1') then
                    ar_state <= PRECHARGE;
                else
                    ar_state <= IDLE;
                end if;
            when PRECHARGE =>
                ar_cmd_r <= CMD_PRECHARGE;
                ar_state <= WAIT_TRP;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                rst_state_count <= '0';
                ar_comp_r     <= '0';
            when WAIT_TRP =>
                ar_cmd_r <= CMD_NOP;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                ar_comp_r     <= '0';
                if wait_state_count >= to_unsigned(trp_wait_count, wait_state_count'length) then
                    ar_state <= AUTOREFRESH;
                    rst_state_count <= '1';
                else
                    ar_state <= WAIT_TRP;
                    rst_state_count <= '0';
                end if;    
            when AUTOREFRESH =>
                ar_cmd_r <= CMD_AUTORFRSH;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                rst_state_count <= '0';
                ar_state <= WAIT_TRFC;
                ar_comp_r     <= '0';
            when WAIT_TRFC =>
                ar_cmd_r <= CMD_NOP;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                ar_comp_r     <= '0';
                if wait_state_count >= to_unsigned(trfc_wait_count, wait_state_count'length) then
                    if refresh_count >= to_unsigned(NUM_OF_SEQ_AREF - 1, refresh_count'length) then
                        ar_state <= FINISH;
                        rst_state_count <= '1';
                        refresh_count <= "0000";
                    else
                        refresh_count <= refresh_count + 1;
                        ar_state <= AUTOREFRESH;
                        rst_state_count <= '1';
                     end if;
                else
                    ar_state <= WAIT_TRFC;
                    rst_state_count <= '0';
                end if; 
             when FINISH =>
                ar_cmd_r <= CMD_NOP;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                rst_state_count <= '0';
                ar_comp_r     <= '1';
                ar_state <= IDLE;
             when others =>
                ar_state <= IDLE;
                ar_cmd_r <= CMD_NOP;
                ar_ba_r  <= "11";
                ar_addr_r <= (others => '1');
                ar_comp_r     <= '0';
                rst_state_count <= '1';
             end case;
           end if; 
end process process_ar_state_machine;

end Behavioral;

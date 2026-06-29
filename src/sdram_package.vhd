----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/20/2026 10:35:46 AM
-- Design Name: 
-- Module Name: sdram_package - Behavioral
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
use IEEE.math_real.all;
-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

package sdram_package is

constant CMD_NOP        : std_logic_vector(3 downto 0) := "0111";
constant CMD_PRECHARGE  : std_logic_vector(3 downto 0) := "0010";
constant CMD_AUTORFRSH  : std_logic_vector(3 downto 0) := "0001";
constant CMD_LOAD_MODE  : std_logic_vector(3 downto 0) := "0000";
constant CMD_ACTIVE     : std_logic_vector(3 downto 0) := "0011";
constant CMD_WRITE      : std_logic_vector(3 downto 0) := "0100";
constant CMD_READ       : std_logic_vector(3 downto 0) := "0101";
constant CMD_BURST_TERM : std_logic_vector(3 downto 0) := "0110";

constant LOAD_MODE_ADDR : std_logic_vector(11 downto 0):= x"037";

type sdram_state is      (IDLE,
                          PWR_ON_WAIT,
                          PRECHARGE,
                          WAIT_TRP,
                          AUTOREFRESH,
                          WAIT_TRFC,
                          LOAD_MODE,
                          WAIT_TMRD,
                          INIT_DONE,
                          SR_PRECHARGE,
                          SR_WAIT_TRP,
                          SR_ENTRY,
                          SR_WAIT_TRFC_1,
                          SR_WAIT,
                          SR_POST_REFRESH,
                          SR_WAIT_TRFC_2,
                          SR_WAIT_TSXR,
                          SR_EXIT,
                          SR_FINISH,
                          FINISH,
                          LMR_PRECHARGE,
                          LMR_WAIT_TRP,
                          LMR_LOAD_MODE,
                          LMR_WAIT_TMRD,
                          ACT,
                          WR_ACTIVE,
                          WR_WAIT_ACTIVE,
                          WR_START_WRITE,
                          WR_WRITING_TERM,
                          WR_WRITING,
                          WR_PRECHARGE,
                          WR_WAIT_TRP,
                          WAIT_TWR,
                          WAIT_WR_REC_DEL,
                          WR_COMPLETE,
                          RD_ACTIVE,
                          RD_WAIT_ACTIVE,
                          RD_START_READ,
                          RD_CAS_WAIT,
                          RD_READ_TERM,
                          RD_READING,
                          RD_PRECHARGE,
                          RD_WAIT_TRP,
                          RD_TWR,
                          RD_WR_REC_DEL,
                          RD_COMPLETE
                          );
function calc_wait_count_mhz( pwr_on_wait : natural;
                          core_freq   : natural) return natural;
                          
function clog2( n : natural) return natural;

function calc_wait_count_ns( wait_val    : natural;
                             core_freq   : natural) return natural;
function max2(a : natural; b : natural) return natural;
function max3(a : natural; b : natural; c : natural) return natural;
end sdram_package;
package body sdram_package is
    function calc_wait_count_mhz( pwr_on_wait : natural;
                              core_freq   : natural) return natural is
             variable result : natural;
             begin
                result := pwr_on_wait * core_freq;   
                return result;              
             end function calc_wait_count_mhz;
    function clog2( n : natural) return natural is
             begin
                if n <= 1 then
                    return 1;
                end if;
                for i in 0 to 30 loop
                    if (2 ** i >= n) then
                        return i;
                    end if;
                end loop;
                 return 31; 
             end function clog2;
    function calc_wait_count_ns( wait_val : natural;
                              core_freq   : natural) return natural is
             variable result : natural;
             begin
                result := natural(ceil(real(wait_val* core_freq / 1000)));   
                return result;              
             end function calc_wait_count_ns;
    function max2(a : natural; b : natural) return natural is
            begin
                if a > b then
                    return a;
                else
                    return b;
                end if;
            end function max2;
    function max3(a : natural; b : natural; c : natural) return natural is
            begin
                return max2(max2(a, b), c);
            end function max3;
end package body;


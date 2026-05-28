----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/23/2026 05:30:43 PM
-- Design Name: 
-- Module Name: M5_cpt - Behavioral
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
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity M5_cpt is
 Port (
     i_clk: in STD_LOGIC;
     i_rst: in STD_LOGIC;
     i_en : in STD_LOGIC;
     o_param : out STD_LOGIC_VECTOR(15 downto 0)
  );
end M5_cpt;

architecture Behavioral of M5_cpt is

signal s_val_cpt : std_logic_vector(15 downto 0):= "0000000000000000";

begin
    process (i_clk, i_rst)
        begin
            if (i_rst = '1') then
                s_val_cpt <= "0000000000000000";
                o_param <= s_val_cpt;
            elsif (rising_edge(i_clk) and i_en = '1') then
                s_val_cpt <= s_val_cpt+1;
                o_param <= s_val_cpt;
            end if;
        end process;
       
end Behavioral;

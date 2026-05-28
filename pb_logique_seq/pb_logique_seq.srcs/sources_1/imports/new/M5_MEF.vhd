----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/25/2026 10:33:27 AM
-- Design Name: 
-- Module Name: M5_MEF - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity M5_MEF is
  Port (
  i_clk         : in std_logic;
  i_reset       : in std_logic;
  i_registre    : in std_logic_vector (23 downto 0);
  o_reset       : out std_logic;
  o_en          : out std_logic
   );
end M5_MEF;

architecture Behavioral of M5_MEF is

type state is (S0, S1, S2);
SIGNAL s_current, s_next : state;



begin
 process (i_clk)
 begin
    if rising_edge(i_clk) then
    s_current <= s_next;
    end if;
 end process;

--transition
process(i_registre, s_current)
    begin
    case s_current is
        when S0 =>
            if (i_registre(23 downto 8) = x"0000") then
                s_next <= s1;
                o_reset <= '0';
                o_en <= '1';
            end if;
        when s1 =>
            if (i_registre(23 downto 8) = x"0000") then
                s_next <= s2;
                o_en <= '0';
            end if;
        when S2 =>
            s_next <= S0;
            o_reset <= '1';
    end case;
end process;


--process (s_current)
--    begin
--        if(s_current = S0) then
--            o_en <= '1';
--        else 
--            o_en <= '0';
--        end if;
--end process;    

end Behavioral;

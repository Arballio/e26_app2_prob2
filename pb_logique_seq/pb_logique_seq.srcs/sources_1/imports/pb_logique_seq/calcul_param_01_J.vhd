---------------------------------------------------------------------------------------------
--    calcul_param_1.vhd
---------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------
--    Université de Sherbrooke - Département de GEGI
--
--    Version         : 5.0
--    Nomenclature    : inspiree de la nomenclature 0.2 GRAMS
--    Date            : 16 janvier 2020, 4 mai 2020
--    Auteur(s)       : 
--    Technologie     : ZYNQ 7000 Zybo Z7-10 (xc7z010clg400-1) 
--    Outils          : vivado 2019.1 64 bits
--
---------------------------------------------------------------------------------------------
--    Description (sur une carte Zybo)
---------------------------------------------------------------------------------------------
--
---------------------------------------------------------------------------------------------
-- À FAIRE: 
-- Voir le guide de la problématique
---------------------------------------------------------------------------------------------
--
---------------------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

Library UNISIM;
use UNISIM.vcomponents.all;

----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------
entity calcul_param_1 is
    Port (
    i_bclk    : in   std_logic; -- bit clock (I2S)
    i_reset   : in   std_logic;
    i_en      : in   std_logic; -- un echantillon present à l'entrée
    i_ech     : in   std_logic_vector (23 downto 0); -- echantillon en entrée
    o_param   : out  std_logic_vector (7 downto 0)   -- paramètre calculé
    );
end calcul_param_1;

----------------------------------------------------------------------------------

architecture Behavioral of calcul_param_1 is

signal compteur : unsigned(15 downto 0) := (others => '0');

type state is (S0, S1, S2, S3);
signal s_current, s_next : state;

begin
----------------------------------------------------------------------------------
-- clk et compteur
----------------------------------------------------------------------------------
process(i_bclk, i_reset)
begin
    if (i_reset = '1') then
        s_current <= S0;
        compteur  <= (others => '0');
        o_param <= "00000000";

    elsif rising_edge(i_bclk) then
        s_current <= s_next;
        
        case s_current is
            when S0 => 
                compteur <= (others => '0');
            when S1 =>
                if (i_en = '1') then
                    compteur <= compteur + 1;
                end if;
            when S2 =>
            if (i_en = '1') then
                compteur <= compteur + 1;
            end if;
            when S3 => 
                o_param <= std_logic_vector(compteur(7 downto 0));

            when others =>
                o_param <= "00000000";            
        end case;
    end if;
end process;

process(i_en)
begin
null;
end process;    

----------------------------------------------------------------------------------
-- Transition
----------------------------------------------------------------------------------
process(s_current, i_ech)
begin
    case s_current is
        when S0 =>
--            if ((i_ech(23 downto 7) = "0000000000000000")) then
--                s_next <= s0;
--            elsif 
            if ((i_ech(23) = '0')) then
                s_next <= S1;              
            else
                s_next <= S0;
            end if;

        when S1 =>
            if (i_ech(23) = '1')then
                s_next <= S2;
            else
                s_next <= S1;
            end if;
            
          
        when S2 =>
            if (i_ech(23) = '0')then
                s_next <= S3;

            else
                s_next <= S2;
            end if;

        when S3 =>
        s_next <= s0;

        when others =>
            s_next <= s0;

    end case; 
end process;

end Behavioral;

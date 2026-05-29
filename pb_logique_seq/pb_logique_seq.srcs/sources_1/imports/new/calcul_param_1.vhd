
---------------------------------------------------------------------------------------------
--    calcul_param_1.vhd
---------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------
--    Universit� de Sherbrooke - D�partement de GEGI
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
-- � FAIRE: 
-- Voir le guide de la probl�matique
---------------------------------------------------------------------------------------------
--
---------------------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;  -- pour les additions dans les compteurs
USE ieee.numeric_std.ALL;
Library UNISIM;
use UNISIM.vcomponents.all;

----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------
entity calcul_param_1a is
    Port (
    i_bclk    : in   std_logic; -- bit clock (I2S)
    i_reset   : in   std_logic;
    i_en      : in   std_logic; -- un echantillon present a l'entr�e
    i_ech     : in   std_logic_vector (23 downto 0); -- echantillon en entr�e
    o_param   : out  std_logic_vector (7 downto 0)   -- param�tre calcul�
    );
end calcul_param_1a;

----------------------------------------------------------------------------------

architecture Behavioral of calcul_param_1a is

---------------------------------------------------------------------------------
-- Signaux

component M5_cpt is
 Port (
 i_clk: in STD_LOGIC;
 i_rst: in STD_LOGIC;
 i_en : in STD_LOGIC;
 o_param : out STD_LOGIC_VECTOR(15 downto 0)
  );
end component;

--component M5_MEMOIRE is
--  Port (
--  i_write : in STD_LOGIC_VECTOR(7 downto 0);
--  i_reset : in std_logic;
--  i_clk: in STD_LOGIC;
--  o_read: out STD_LOGIC_VECTOR(7 downto 0)
--   );
--end component;

component M5_MEF is
  Port (
  i_clk         : in std_logic;
  i_reset       : in std_logic;
  i_registre    : in std_logic_vector (23 downto 0);
  o_reset       : out std_logic;
  o_en          : out std_logic
   );
end component;

----------------------------------------------------------------------------------
    
signal s_en,s_reset, cpt_rst: std_logic;
signal compteur: std_logic_vector(15 downto 0);
---------------------------------------------------------------------------------------------
--    Description comportementale

---------------------------------------------------------------------------------------------
begin 

    MEF: M5_MEF port map(
    i_clk => i_bclk,
    i_reset => i_reset,
    i_registre => i_ech,
    o_reset    => s_reset,
    o_en => s_en
    );
    
--    MEM: M5_MEMOIRE Port map (
--    i_write => compteur,
--    i_reset => reset,
--    i_clk => i_bclk,
--    o_read => o_param
--    );

    cpt_rst <= ((i_reset or s_reset));
 
    CPT: M5_cpt port map (
    i_clk => i_bclk,
    i_rst => cpt_rst,
    i_en => s_en,
    o_param => compteur
    );
    
    proc: process (s_en,compteur)
    begin
    
        if(falling_edge(s_en)) then
            o_param <= compteur(15 downto 8);
        end if;      
 
    end process;
    
end Behavioral;

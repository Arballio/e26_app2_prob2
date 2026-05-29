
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

--component M5_cpt is
-- Port (
-- clk: in STD_LOGIC;
-- i_reset: in STD_LOGIC;
-- o_param : out STD_LOGIC_VECTOR(7 downto 0)
--  );
--end component;

--component M5_MEMOIRE is
--  Port (
--  i_write : in STD_LOGIC_VECTOR(7 downto 0);
--  i_reset : in std_logic;
--  i_clk: in STD_LOGIC;
--  o_read: out STD_LOGIC_VECTOR(7 downto 0)
--   );
--end component;

--component M5_MEF is
--  Port (
--  i_clk : in std_logic;
--  o_en : out std_logic;
--  i_registre : in std_logic_vector (23 downto 0) 
--   );
--end component;

----------------------------------------------------------------------------------
    
signal reset: std_logic;
--signal compteur: std_logic_vector(7 downto 0);
signal compteur: std_logic_vector(7 downto 0);
--signal compteur : unsigned(57 downto 0) := (others => '0');
signal zero: std_logic := '0';
--signal sec_par_tic : std_logic_vector(0 downto -23):="0000000000000000010001";
--signal sec_par_tic : unsigned(23 downto 0) := to_unsigned(7, 24);

type state is (S0, S1, S2, S3);
signal s_current, s_next : state;


---------------------------------------------------------------------------------------------
--    Description comportementale

---------------------------------------------------------------------------------------------
begin 
-- Changement d'etats
    process(i_bclk,s_next,s_current)
    begin
        if rising_edge(i_bclk) then
            s_current <= s_next;
        end if;
    end process;
    
    
   --Condition de transition 
    process ( s_current,i_ech,i_reset,s_next)
        begin
            case s_current is
            when S0 =>
                if ((i_ech(23) = '0') and(i_en = '1')) then
                    s_next <= S1;              
                else
                    s_next <= s0;
                end if;
     --           if (i_ech = "00000000000000000000000" AND zero = '0') then
    --            s_next <= S1;
    --            zero <= '1';
   --             end if;
            when s1 =>
                if ((i_ech(23) = '0')and(i_en = '1')) then
                    s_next <= S2;
                elsif (i_ech(23)='1' or i_reset = '1') then
                    s_next <= s0;
  --              if (i_ech = "00000000000000000000000" AND zero = '1') then
  --              s_next <= s2;
  --              zero <= '0';
                end if;
            when s2 =>
            if ((i_ech(23) = '0')and(i_en = '1')) then
                    s_next <= S3;
                    elsif (i_ech(23)='1' or i_reset = '1') then
                    s_next <= s0;
                    end if;
  --              s_next <= S0;
  --              zero <= '0'; 
            when s3 =>
            if ((i_ech(23) = '0')and(i_en = '1')) then
                    s_next <= S3;
                    elsif (i_ech(23)='1' or i_reset = '1') then
                    s_next <= s0;
                    end if;
  
            end case;
    end process;
    
    
    
    
    --calcul lors d'etat
     process ( s_current, compteur) 
        begin
            case s_current is  
            when s0 => 
            compteur <= "00000000"  ;           
            when s1 =>
      
            when s2 =>
                compteur <= (compteur+"10");
                o_param <=  compteur(6 downto 0) & '0'; 
                --compteur <= std_logic_vector(unsigned(compteur) * 2 * unsigned(sec_par_tic));
            when s3 => 
                compteur <= compteur+("01");
                 o_param <=  compteur(6 downto 0) & '0';
                
            end case;
    end process;
    
    
    

   -- MEF: M5_MEF port map(
   -- i_clk => i_bclk,
    --o_en => reset,
    --i_registre => i_ech
    --);
    
   -- MEM: M5_MEMOIRE Port map (
   -- i_write => compteur,
   -- i_reset => reset,
   -- i_clk => i_bclk,
   -- o_read => o_param
   -- );
 
--    CPT: M5_cpt port map (
--    clk => i_bclk,
--    i_reset => reset,
--    o_param => compteur
--    );
 
end Behavioral;
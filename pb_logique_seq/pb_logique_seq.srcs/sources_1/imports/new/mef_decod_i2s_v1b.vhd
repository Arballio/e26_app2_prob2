---------------------------------------------------------------------------------------------
-- circuit mef_decod_i2s_v1b.vhd                   Version mise en oeuvre avec des compteurs
---------------------------------------------------------------------------------------------
-- Universit  de Sherbrooke - D partement de GEGI
-- Version         : 1.0
-- Nomenclature    : 0.8 GRAMS
-- Date            : 7 mai 2019
-- Auteur(s)       : Daniel Dalle
-- Technologies    : FPGA Zynq (carte ZYBO Z7-10 ZYBO Z7-20)
--
-- Outils          : vivado 2019.1
---------------------------------------------------------------------------------------------
-- Description:
-- MEF pour decodeur I2S version 1b
-- La MEF est substituee par un compteur
--
-- notes
-- frequences (peuvent varier un peu selon les contraintes de mise en oeuvre)
-- i_lrc        ~ 48.    KHz    (~ 20.8    us)
-- d_ac_mclk,   ~ 12.288 MHz    (~ 80,715  ns) (non utilisee dans le codeur)
-- i_bclk       ~ 3,10   MHz    (~ 322,857 ns) freq mclk/4
-- La dur e d'une p riode reclrc est de 64,5 p riodes de bclk ...
--
-- Revision  
-- Revision 14 mai 2019 (version ..._v1b) composants dans entit s et fichiers distincts
---------------------------------------------------------------------------------------------
--   faire :
--
--
---------------------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;  -- pour les additions dans les compteurs

entity mef_decod_i2s_v1b is
   Port ( 
   i_bclk      : in std_logic;
   i_reset     : in    std_logic; 
   i_lrc       : in std_logic;
   i_cpt_bits  : in std_logic_vector(6 downto 0);
 --  
   o_bit_enable     : out std_logic ;  --
   o_load_left      : out std_logic ;  --
   o_load_right     : out std_logic ;  --
   o_str_dat        : out std_logic ;  --  
   o_cpt_bit_reset  : out std_logic   -- 
   
);
end mef_decod_i2s_v1b;

architecture Behavioral of mef_decod_i2s_v1b is


--Definition des etats (I -> Init  L -> Load  S -> Stop)(L -> Left  R -> Right) 
   type State is (
         init,
         IL,
         LL,
         SL,
         IR,
         LR,
         SR
         );
         
    signal s_current, s_next : State;
    signal   d_reclrc_prec  : std_logic ;  --
    
    
    
  -- Assignation du prochain etat
begin
   process(i_bclk, i_reset)
    begin
       if (i_reset ='1') then
             s_current <= init;
       else
           if rising_edge(i_bclk) then
                 s_current <= s_next;
           end if;
       end if;
    end process;


-- Condition de transition
transitions: process(i_lrc , s_current, i_cpt_bits)
begin
   case s_current is
        when init =>
            if (rising_edge(i_lrc)) then
                s_next <= IL;
            end if;
         when IL =>
             s_next <= LL;
         when LL =>
            if(i_cpt_bits = "0010111") then 
                 s_next <= SL;
             --else
             --    s_next <= LL;
             end if;
         when SL =>
            if(   i_cpt_bits = "0011000"  ) then
                s_next <= IR;
            else
                s_next <= SL;
            end if;
         when IR =>
            if (falling_edge(i_lrc)) then
                s_next <= LR;
            end if;          
         when LR =>
            if(   i_cpt_bits = "0010111"  ) then
            --
            --if (i_lrc = '0') then
                 s_next <= SR;
             --else
               --s_next <= LR;
             end if;
         when SR =>
            if(   i_cpt_bits = "0011000"  ) then
                 s_next <= init;
            end if;          
         when others =>
             s_next <= init;
     end case;
  end process;




 sortie: process(s_current, i_lrc)
  begin
  
   case s_current is
        when init =>
            o_bit_enable    <= '1';
            o_str_dat          <= '0';
            o_load_left        <= '0';
            o_load_right       <= '0';
       when IL=>
            o_bit_enable    <= '1';
            o_str_dat          <= '0';
            o_load_left        <= '0';
            o_load_right       <= '0';
        when LL=>
            o_bit_enable    <= '1';
            o_str_dat          <= '0';
            o_load_left        <= '0';
            o_load_right       <= '0';
        when SL=>
            o_bit_enable    <= '0';
            o_str_dat          <= '0';
            o_load_left        <= '1';
            o_load_right       <= '0';
        when IR=>
            o_bit_enable    <= '0';
            o_str_dat          <= '0';
            o_load_left        <= '0';
            o_load_right       <= '0';
        when LR =>
            o_bit_enable    <= '1';
            o_str_dat          <= '0';
            o_load_left        <= '0';
            o_load_right       <= '0';
      --
        when SR=>
            o_bit_enable    <= '0';
            o_str_dat          <= '1';
            o_load_left        <= '0';
            o_load_right       <= '1';
     end case;
    
    end process;





   -- pour detecter transitions d_ac_reclrc
   reglrc_I2S: process ( i_bclk)
   begin
   if i_bclk'event and (i_bclk = '1') then
        d_reclrc_prec <= i_lrc;
   end if;
   end process;
   
  -- synch compteur codeur
   rest_cpt: process (i_lrc, d_reclrc_prec, i_reset)
      begin
         o_cpt_bit_reset <= (d_reclrc_prec xor i_lrc) or i_reset;
      end process;
      

     -- decodage compteur avec case ...   
    --    sig_ctrl_I2S:  process (i_cpt_bits, i_lrc )
      --      begin
        --        case i_cpt_bits is
           --      when "0000000" =>
          --          o_bit_enable     <= '1';
           --          o_load_left      <= '0';
             --        o_load_right     <= '0';
             --        o_str_dat        <= '0';
             --    when   "0000001"  |  "0000010"  |  "0000011"  |  "0000100"  
             --          |  "0000101"  |  "0000110"  |  "0000111"  |  "0001000" 
             --          |  "0001001"  |  "0001010"  |  "0001011"  |  "0001100" 
             --          |  "0001101"  |  "0001110"  |  "0001111"  |  "0010000"  
             --          |  "0010001"  |  "0010010"  |  "0010011"  |  "0010100" 
             --          |  "0010101"  |  "0010110"  |  "0010111"   
             --       =>
             --        o_bit_enable     <= '1';
              --       o_load_left      <= '0';
              --       o_load_right     <= '0';
              --       o_str_dat        <= '0';
              --   when   "0011000"  =>
              --       o_bit_enable     <= '0';
              --       o_load_left      <= not i_lrc;
              --       o_load_right     <=  i_lrc;
              --       o_str_dat        <= '0';
              --   when    "0011001"  =>
              --      o_bit_enable     <= '0';
              --      o_load_left     <= '0';
              --      o_load_right     <= '0';
              --      o_str_dat        <=  i_lrc;
              --   when  others  =>
              --      o_bit_enable     <= '0';
              --      o_load_left      <= '0';
              --      o_load_right     <= '0';
              --      o_str_dat        <= '0';
              --   end case;
             --end process;

     end Behavioral;
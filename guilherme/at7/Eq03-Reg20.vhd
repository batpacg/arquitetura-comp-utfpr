--
-- Título       : Registrador de 20 bits
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Reg20 is
  port(
    inVal  : in  std_logic_vector(19 downto 0);
    inClk  : in  std_logic;
    inRst  : in  std_logic;
    inWE   : in  std_logic;
    outVal : out std_logic_vector(19 downto 0)
  );
end entity;

architecture Arch of Reg20 is
begin
  process (inCLK, inRST)
  begin
    if inRST = '1' then
      outVal <= (others => '0');
    elsif rising_edge(inCLK) then
      if inWE = '1' then
        outVal <= inVal;
      end if;
    end if;
  end process;
end Arch;

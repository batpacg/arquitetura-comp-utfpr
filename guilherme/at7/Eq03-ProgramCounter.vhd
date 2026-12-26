--
-- Título        : Contador de Programa
-- Autor(es)[RA] : Guilherme Pacheco Batista [2404753]
--                 Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ProgramCounter is
  port(
    inClk     : in  std_logic;
    inRst     : in  std_logic;
    -- Assume-se que esse endereço é relativo.
    inJmpAddr : in  std_logic_vector(6 downto 0);
    inDoInc   : in  std_logic;
    inDoJmp   : in  std_logic;
    outAddr   : out std_logic_vector(6 downto 0)
  );
end entity;

architecture Arch of ProgramCounter is
  signal sigAddr : signed(6 downto 0);
begin

  process(inClk, inRst) is
  begin
    if inRst = '1' then
      sigAddr <= (others => '0');
    elsif rising_edge(inClk) then
      if inDoJmp = '1' then
        sigAddr <= sigAddr + signed(inJmpAddr);
      elsif inDoInc = '1' then
        sigAddr <= sigAddr + 1;
      end if;
    end if;
  end process;

  outAddr <= std_logic_vector(sigAddr);

end architecture;

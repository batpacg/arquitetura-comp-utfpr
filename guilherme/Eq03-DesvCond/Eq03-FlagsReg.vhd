--
-- Título       : Registrador de flags
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Guarda as flags da ULA da ultima instrucao aritmetica executada, do jeito
-- que o enunciado do lab 7 cita nas ISAs do tipo CISC e ARM: a instrucao de
-- comparacao (uma subtracao) deixa as flags armazenadas e a instrucao de
-- desvio condicional, na sequencia, so' olha para elas.
--
--   inZ  : resultado da ULA igual a zero
--   inLT : entrada A da ULA menor que a entrada B (comparacao sem sinal)
--
-- A carga acontece quando inLOAD = '1', ou seja, na borda do estado EXECUTA
-- das instrucoes aritmeticas. NOP, JMP e os desvios nao mexem nas flags.
--

library ieee;
use ieee.std_logic_1164.all;

entity FlagsReg is
  port(
    inCLK  : in  std_logic;   -- clock geral
    inRST  : in  std_logic;   -- reset assincrono, zera as flags
    inLOAD : in  std_logic;   -- habilita a carga das flags
    inZ    : in  std_logic;   -- flag zero vinda da ULA
    inLT   : in  std_logic;   -- flag menor que vinda da ULA
    outZ   : out std_logic;   -- flag zero armazenada
    outLT  : out std_logic    -- flag menor que armazenada
  );
end entity;

architecture Arch of FlagsReg is
  signal s_Z  : std_logic;
  signal s_LT : std_logic;
begin

  process(inCLK, inRST)
  begin
    if inRST = '1' then
      s_Z  <= '0';
      s_LT <= '0';
    elsif rising_edge(inCLK) then
      if inLOAD = '1' then
        s_Z  <= inZ;
        s_LT <= inLT;
      end if;
    end if;
  end process;

  outZ  <= s_Z;
  outLT <= s_LT;

end Arch;

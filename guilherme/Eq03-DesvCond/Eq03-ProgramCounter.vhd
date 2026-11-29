--
-- Título       : Program Counter (contador de programa de 8 bits)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Registrador que guarda o endereco da instrucao corrente. Quem manda nele e'
-- a Unidade de Controle:
--
--   inJMP = '1' : carrega inDEST                 (salto absoluto, JMP)
--   inREL = '1' : carrega PC + 1 + inOFFSET      (salto relativo, desvio
--                                                 condicional tomado)
--   inINC = '1' : soma 1                         (proxima instrucao)
--   nenhum      : mantem o valor, enquanto a instrucao e' buscada e
--                 decodificada
--
-- Lab 7: entrou o salto relativo. O destino e' contado a partir da instrucao
-- seguinte, como no MIPS: PC + 1 + offset. O offset ja' chega aqui estendido
-- em sinal para 8 bits, entao a soma em complemento de 2 funciona tanto para
-- frente quanto para tras.
--
-- Tem 8 bits para casar com o campo de endereco do RAMDisp usado na FPGA
-- (20 bits = 8 do PC + 12 da instrucao). Como a ROM tem 128 posicoes, apenas
-- os 7 bits menos significativos chegam a ela.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ProgramCounter is
  port(
    inCLK    : in  std_logic;                     -- clock geral
    inRST    : in  std_logic;                     -- reset assincrono, volta a zero
    inINC    : in  std_logic;                     -- incrementa o PC
    inJMP    : in  std_logic;                     -- carrega inDEST no PC
    inREL    : in  std_logic;                     -- salto relativo
    inDEST   : in  std_logic_vector(7 downto 0);  -- destino do salto absoluto
    inOFFSET : in  std_logic_vector(7 downto 0);  -- offset ja' estendido em sinal
    outPC    : out std_logic_vector(7 downto 0)   -- endereco da instrucao corrente
  );
end entity;

architecture Arch of ProgramCounter is
  signal s_PC : unsigned(7 downto 0);
begin

  process(inCLK, inRST)
  begin
    if inRST = '1' then
      s_PC <= (others => '0');
    elsif rising_edge(inCLK) then
      if inJMP = '1' then
        s_PC <= unsigned(inDEST);
      elsif inREL = '1' then
        s_PC <= s_PC + 1 + unsigned(inOFFSET);
      elsif inINC = '1' then
        s_PC <= s_PC + 1;
      end if;
    end if;
  end process;

  outPC <= std_logic_vector(s_PC);

end Arch;

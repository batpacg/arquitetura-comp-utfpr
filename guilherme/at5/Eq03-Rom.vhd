--
-- Título       : ROM de programa (128 enderecos de 12 bits)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista [2404753]
--                Ramon M. P. Mariano       [2028905]
--
-- Memoria de programa, somente leitura e combinacional: o endereco vindo do
-- PC seleciona a instrucao, que fica disponivel na saida sem esperar clock.
--
-- Formato da instrucao (12 bits):
--   instr(11 downto 8) = opcode
--   instr( 7 downto 0) = argumento (endereco de destino, nos saltos)
--
-- Opcodes implementados:
--   x"0" NOP : nao faz nada, o PC apenas incrementa
--   x"1" JMP : carrega o argumento no PC (salto incondicional)
--
-- Programa gravado (laco infinito com dois saltos):
--   00..02 : NOP
--   03     : JMP 64   -> salta para o meio do programa
--   64..66 : NOP
--   67     : JMP 0    -> salta de volta para o inicio
--   demais : NOP
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Rom is
  port(
    inADDR  : in  std_logic_vector(6  downto 0);  -- endereco (0 a 127)
    outDATA : out std_logic_vector(11 downto 0)   -- instrucao lida
  );
end entity;

architecture Arch of Rom is
  type t_memoria is array (0 to 127) of std_logic_vector(11 downto 0);
  constant c_PROGRAMA : t_memoria := (
    --  endereco                instrucao      comentario
      0 => x"000",  -- NOP
      1 => x"000",  -- NOP
      2 => x"000",  -- NOP
      3 => x"140",  -- JMP 64   : primeiro salto, para o meio do programa
     64 => x"000",  -- NOP
     65 => x"000",  -- NOP
     66 => x"000",  -- NOP
     67 => x"100",  -- JMP 0    : segundo salto, de volta para o inicio
    others => x"000"
  );
begin
  outDATA <= c_PROGRAMA(to_integer(unsigned(inADDR)));
end Arch;

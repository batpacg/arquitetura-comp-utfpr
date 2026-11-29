--
-- Título       : ROM de programa (128 enderecos de 12 bits)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Memoria de programa, somente leitura e combinacional: o endereco vindo do
-- PC seleciona a instrucao, que fica disponivel na saida sem esperar clock.
--
-- O formato das instrucoes esta documentado em Eq03-ISA.txt. Em resumo:
--
--   tipo R/I : opcode(3) | rd(3) | rs(3) | rt ou imediato(3)
--   tipo J   : opcode(3) | endereco(9)
--
--   000 NOP                 nada acontece
--   001 ADDI rd, rs, imm    rd <- rs + imm
--   010 ADD  rd, rs, rt     rd <- rs + rt
--   011 SUB  rd, rs, rt     rd <- rs - rt
--   100 SUBI rd, rs, imm    rd <- rs - imm
--   101 DIV  rd, rs, rt     rd <- rs / rt
--   110 DIVI rd, rs, imm    rd <- rs / imm
--   111 JMP  endereco       PC <- endereco
--
-- MOV rd, rs e' escrito como ADD rd, rs, R0, ja' que R0 vale sempre zero.
--
-- =============================================================================
-- PROGRAMA (o do enunciado do lab 6)
--
--   end.  codigo    assembly              efeito
--   ----  --------  --------------------  ---------------------------------
--     0   001_100_000_100  ADDI R4, R0, 4   R4 <- 4
--     1   001_101_000_110  ADDI R5, R0, 6   R5 <- 6
--     2   010_110_100_101  ADD  R6, R4, R5  R6 <- R4 + R5   (volta do laco)
--     3   100_110_110_010  SUBI R6, R6, 2   R6 <- R6 - 2
--     4   111_000001111    JMP  15          salta para o endereco 15
--   5-14  000_000_000_000  NOP              nao usados
--    15   010_100_110_000  ADD  R4, R6, R0  R4 <- R6        (MOV R4, R6)
--    16   110_111_110_011  DIVI R7, R6, 3   R7 <- R6 / 3
--    17   111_000000010    JMP  2           volta para a terceira instrucao
--
-- Primeira passagem: R4=4, R5=6, R6=10, R6=8, R4=8, R7=8/3=2
-- Segunda passagem : R6=8+6=14, R6=12, R4=12, R7=12/3=4
-- Terceira         : R6=12+6=18, R6=16, R4=16, R7=16/3=5
-- e assim por diante, em laco infinito.
-- =============================================================================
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
      0 => b"001_100_000_100",  -- ADDI R4, R0, 4    : R4 <- 4
      1 => b"001_101_000_110",  -- ADDI R5, R0, 6    : R5 <- 6
      2 => b"010_110_100_101",  -- ADD  R6, R4, R5   : R6 <- R4 + R5
      3 => b"100_110_110_010",  -- SUBI R6, R6, 2    : R6 <- R6 - 2
      4 => b"111_000001111",    -- JMP  15           : salta para o endereco 15
     15 => b"010_100_110_000",  -- ADD  R4, R6, R0   : R4 <- R6 (MOV R4, R6)
     16 => b"110_111_110_011",  -- DIVI R7, R6, 3    : R7 <- R6 / 3
     17 => b"111_000000010",    -- JMP  2            : volta para a 3a instrucao
    others => b"000_000_000_000" -- NOP
  );
begin
  outDATA <= c_PROGRAMA(to_integer(unsigned(inADDR)));
end Arch;

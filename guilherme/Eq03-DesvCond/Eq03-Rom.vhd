--
-- Título       : ROM de programa (128 enderecos de 12 bits)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Memoria de programa, somente leitura e combinacional. O generic g_PROG
-- escolhe qual dos dois programas do lab 7 fica gravado:
--
--   g_PROG = 0 : multiplicacao por software, 5 x 7 = 35
--   g_PROG = 1 : mesma rotina com parcela grande, para mostrar o overflow
--
-- O formato das instrucoes esta documentado em Eq03-ISAv2.txt. Em resumo:
--
--   tipo R/I : opcode(3) | rd(3) | rs(3) | rt ou imediato(3)
--   tipo B   : opcode(3) | cond(2) | offset(7)      salto relativo PC+1+offset
--   tipo J   : opcode(3) | endereco(9)              salto absoluto
--
--   000 NOP                 nada acontece
--   001 ADDI rd, rs, imm    rd <- rs + imm
--   010 ADD  rd, rs, rt     rd <- rs + rt
--   011 SUB  rd, rs, rt     rd <- rs - rt      (usada tambem como comparacao)
--   100 SUBI rd, rs, imm    rd <- rs - imm
--   101 BR   cond, offset   desvio condicional relativo  (cond 00 EQ, 01 NE,
--                                                         10 LT, 11 GE)
--   110 DIVI rd, rs, imm    rd <- rs / imm
--   111 JMP  endereco       PC <- endereco
--
-- =============================================================================
-- PROGRAMA 0 - MULTIPLICACAO POR SOFTWARE (R2 = R4 x R5 = 5 x 7 = 35)
--
-- Equivale ao exemplo em MIPS do enunciado, sem a chamada e o retorno de
-- sub-rotina (jal/jr), como se a funcao fosse inline.
--
--   assembly                      efeito
--   ----------------------------  --------------------------------------------
--          ADDI R4, R0, 5         R4 <- 5   quantas vezes somar
--          ADDI R5, R0, 7         R5 <- 7   parcela
--          ADDI R3, R0, 0         i  <- 0   contador
--          ADDI R2, R0, 0         r  <- 0   resultado
--   again: ADDI R3, R3, 1         i  <- i + 1
--          ADD  R1, R2, R0        s  <- r   guarda a soma anterior
--          ADD  R2, R2, R5        r  <- r + R5
--          SUB  R6, R2, R1        compara r com s: flag LT = (r < s)
--          BR   LT, +4            se estourou, vai para o laco de overflow
--          SUB  R6, R3, R4        compara i com R4: flag Z = (i = R4)
--          BR   NE, -7            enquanto i /= R4, volta para again
--   fim:   JMP  11                laco infinito, fim normal
--   ovf:   JMP  13                laco infinito, fim por overflow
--
-- Resultado esperado: R2 = 35, R3 = 5, e o programa para no endereco 11.
--
-- =============================================================================
-- PROGRAMA 1 - MESMA ROTINA MOSTRANDO O OVERFLOW
--
-- O imediato tem 3 bits, entao a parcela grande e' montada dobrando R5 dezenove
-- vezes ate' chegar a 2^19 = 524288. Com isso a segunda soma estoura os 20 bits
-- do registrador: r volta para zero, fica menor que a soma anterior, a flag LT
-- acende e o programa cai no laco de overflow.
--
--   assembly                      efeito
--   ----------------------------  --------------------------------------------
--          ADDI R5, R0, 1         R5 <- 1
--          ADD  R5, R5, R5        (19 vezes) R5 <- 2^19 = 524288
--          ADDI R4, R0, 7         R4 <- 7   quantas vezes somar
--          ADDI R3, R0, 0         i  <- 0
--          ADDI R2, R0, 0         r  <- 0
--   again: ADDI R3, R3, 1         i  <- i + 1
--          ADD  R1, R2, R0        s  <- r
--          ADD  R2, R2, R5        r  <- r + R5
--          SUB  R6, R2, R1        compara r com s: flag LT = (r < s)
--          BR   LT, +4            na 2a volta r estoura e o desvio e' tomado
--          SUB  R6, R3, R4        compara i com R4
--          BR   NE, -7            enquanto i /= R4, volta para again
--   fim:   JMP  30                laco infinito, fim normal
--   ovf:   JMP  32                laco infinito, fim por overflow
--
-- =============================================================================
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Rom is
  generic(
    g_PROG : natural := 0                         -- 0 multiplicacao, 1 overflow
  );
  port(
    inADDR  : in  std_logic_vector(6  downto 0);  -- endereco (0 a 127)
    outDATA : out std_logic_vector(11 downto 0)   -- instrucao lida
  );
end entity;

architecture Arch of Rom is

  type t_memoria is array (0 to 127) of std_logic_vector(11 downto 0);

  -- ---------------------------------------------------------------------------
  -- PROGRAMA 0: multiplicacao 5 x 7
  -- ---------------------------------------------------------------------------
  constant c_MULT : t_memoria := (
      0 => b"001_100_000_101",  -- ADDI R4, R0, 5   : R4 <- 5 (vezes)
      1 => b"001_101_000_111",  -- ADDI R5, R0, 7   : R5 <- 7 (parcela)
      2 => b"001_011_000_000",  -- ADDI R3, R0, 0   : i <- 0
      3 => b"001_010_000_000",  -- ADDI R2, R0, 0   : r <- 0
      4 => b"001_011_011_001",  -- ADDI R3, R3, 1   : again: i <- i + 1
      5 => b"010_001_010_000",  -- ADD  R1, R2, R0  : s <- r
      6 => b"010_010_010_101",  -- ADD  R2, R2, R5  : r <- r + R5
      7 => b"011_110_010_001",  -- SUB  R6, R2, R1  : flags, LT = (r < s)
      8 => b"101_10_0000100",   -- BR   LT, +4      : se overflow vai para 13
      9 => b"011_110_011_100",  -- SUB  R6, R3, R4  : flags, Z = (i = R4)
     10 => b"101_01_1111001",   -- BR   NE, -7      : volta para again (end. 4)
     11 => b"111_000001011",    -- JMP  11          : fim normal, laco infinito
     13 => b"111_000001101",    -- JMP  13          : fim por overflow
    others => b"000_000_000_000" -- NOP
  );

  -- ---------------------------------------------------------------------------
  -- PROGRAMA 1: mesma rotina com parcela 2^19, que estoura os 20 bits
  -- ---------------------------------------------------------------------------
  constant c_OVERFLOW : t_memoria := (
      0 => b"001_101_000_001",  -- ADDI R5, R0, 1   : R5 <- 1
      1 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 2
      2 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 4
      3 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 8
      4 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 16
      5 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 32
      6 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 64
      7 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 128
      8 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 256
      9 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 512
     10 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 1024
     11 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 2048
     12 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 4096
     13 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 8192
     14 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 16384
     15 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 32768
     16 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 65536
     17 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 131072
     18 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 262144
     19 => b"010_101_101_101",  -- ADD  R5, R5, R5  : R5 <- 524288 = 2^19
     20 => b"001_100_000_111",  -- ADDI R4, R0, 7   : R4 <- 7 (vezes)
     21 => b"001_011_000_000",  -- ADDI R3, R0, 0   : i <- 0
     22 => b"001_010_000_000",  -- ADDI R2, R0, 0   : r <- 0
     23 => b"001_011_011_001",  -- ADDI R3, R3, 1   : again: i <- i + 1
     24 => b"010_001_010_000",  -- ADD  R1, R2, R0  : s <- r
     25 => b"010_010_010_101",  -- ADD  R2, R2, R5  : r <- r + R5
     26 => b"011_110_010_001",  -- SUB  R6, R2, R1  : flags, LT = (r < s)
     27 => b"101_10_0000100",   -- BR   LT, +4      : na 2a volta vai para 32
     28 => b"011_110_011_100",  -- SUB  R6, R3, R4  : flags, Z = (i = R4)
     29 => b"101_01_1111001",   -- BR   NE, -7      : volta para again (end. 23)
     30 => b"111_000011110",    -- JMP  30          : fim normal, laco infinito
     32 => b"111_000100000",    -- JMP  32          : fim por overflow
    others => b"000_000_000_000" -- NOP
  );

  signal s_idx : integer range 0 to 127;

begin
  s_idx <= to_integer(unsigned(inADDR));

  -- o generic escolhe, na elaboracao, qual dos dois programas esta' gravado
  outDATA <= c_MULT(s_idx) when g_PROG = 0 else c_OVERFLOW(s_idx);
end Arch;

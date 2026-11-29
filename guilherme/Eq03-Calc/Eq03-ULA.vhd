--
-- Título       : ULA de 20 bits
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Lab 6: a selecao de operacao passou de 2 para 3 bits e entrou a divisao de
-- inteiros, pedida pelo enunciado. Os codigos antigos continuam valendo nos
-- tres bits menos significativos (000 soma, 001 subtracao, 010 multiplicacao,
-- 011 xor) e a divisao entrou como 100.
--
--   inOP = "000" : A + B
--   inOP = "001" : A - B
--   inOP = "010" : A * B   (produto truncado em 20 bits)
--   inOP = "011" : A xor B
--   inOP = "100" : A / B   (divisao inteira; com B = 0 o resultado e' zero)
--
-- Flags:
--   outZ  : resultado igual a zero
--   outLT : A < B (sem sinal)
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Ula is
  port(
    inOP  : in  std_logic_vector(2  downto 0);
    inA   : in          unsigned(19 downto 0);
    inB   : in          unsigned(19 downto 0);
    outR  : out         unsigned(19 downto 0);
    outZ  : out                     std_logic;
    outLT : out                     std_logic
  );
end entity;

architecture Arch of Ula is
  signal s_outR : unsigned(19 downto 0);
  signal s_div  : unsigned(19 downto 0);
begin
  -- divisao protegida: divisor zero devolve zero em vez de erro na simulacao
  s_div <= (others => '0') when inB = "00000000000000000000" else
           inA / inB;

  s_outR  <= (inA + inB)                                  when inOP = "000" else
             (inA - inB)                                  when inOP = "001" else
             resize(inA * inB, 20)                        when inOP = "010" else
             ((inA and (not inB)) or ((not inA) and inB)) when inOP = "011" else
             s_div                                        when inOP = "100" else
             "00000000000000000000";
  outR  <= s_outR;
  outZ  <= '1' when s_outR = "00000000000000000000" else '0';
  outLT <= '1' when inA < inB else '0';
end Arch;

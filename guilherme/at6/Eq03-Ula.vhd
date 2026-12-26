--
-- Título        : Ula
-- Autor(es)[RA] : Guilherme Pacheco Batista [2404753]
--                 Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Ula is
  port(
    inOp  : in  std_logic_vector(1  downto 0);
    inA   : in  std_logic_vector(19 downto 0);
    inB   : in  std_logic_vector(19 downto 0);
    outR  : out std_logic_vector(19 downto 0);
    outZ  : out                     std_logic;
    outLT : out                     std_logic
  );
end entity;

architecture Arch of Ula is
  signal sigR : signed(19 downto 0);
  signal sigA : signed(19 downto 0);
  signal sigB : signed(19 downto 0);
begin
  sigA <= signed(inA);
  sigB <= signed(inB);
  sigR  <= (sigA + sigB)          when inOp = "00" else
          (sigA - sigB)           when inOp = "01" else
          resize(sigA * sigB, 20) when inOp = "10" else
          sigA / sigB             when inOp = "11" and sigB /= 0 else (others => '0');
  outR  <= std_logic_vector(sigR);
  outZ  <= '1' when sigR = 0 else '0';
  outLT <= '1' when inA < inB else '0';
end architecture;

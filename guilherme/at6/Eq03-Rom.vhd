--
-- Título        : Rom
-- Autor(es)[RA] : Guilherme Pacheco Batista [2404753]
--                 Ramon M. P. Mariano       [2028905]
--
-- As instruções em si tem 16 bits, mas o tamanho padrão das words é 20 bits.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Rom is
  port(
    inAddr  : in  std_logic_vector(6  downto 0);
    outInst : out std_logic_vector(19 downto 0)
  );
end entity;

architecture Arch of Rom is
  type memory_t is array (0 to 127) of std_logic_vector(19 downto 0);
  constant MEMORY : memory_t := (
    --    Endereço          | Instrução     | Comentário
    --    --------          | ---------     | ----------
    0      => x"02404",  -- | MOV R4,4      | Carrega R4 com o valor 4
    1      => x"02506",  -- | MOV R5,6      | Carrega R5 com 6
    2      => x"0192E",  -- | ADD R6,R5,R4  | Soma R4 com R5 e guarda em R6
    3      => x"01EB6",  -- | SUB R6,R6,2   | Subtrai 2 de R6
    4      => x"0E00B",  -- | B   end15     | Salta para o endereço 15, 11 para frente
    15     => x"00034",  -- | MOV R4,R6     | Copia R6 para R4
    16     => x"02703",  -- | MOV R7,3      | Copia R6 para R4
    17     => x"04337",  -- | DIV R7,R6,3   | Calcula a divisão e R6 por 3 e guarda em R7
    18     => x"0E7F0",  -- | B   end3      | Salta para a terceira instrução (2=>...), 16 para trás
    others => x"00000"
  );
begin
  outInst <= MEMORY(to_integer(unsigned(inAddr)));
end Arch;

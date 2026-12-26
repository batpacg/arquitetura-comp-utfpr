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
    --    Endereço          | Instrução      | Comentário
    0      => x"02405",  -- | MOV R4,#5      | 1 parâmetro
    1      => x"0250A",  -- | MOV R5,#10     | 2 parâmetro
    2      => x"02100",  -- | MOV R1,#0      | contador ($11)
    3      => x"02200",  -- | MOV R2,#0      | resultado ($2)
    4      => x"01C49",  -- | ADD R1,R1,#1   | again:
    5      => x"01952",  -- | ADD R2,R2,R5   | acumula
    6      => x"01B0B",  -- | SUB R3,R1,R4   | R3 ($10) = R1 - R4, atualiza Z
    7      => x"0D1FD",  -- | BNE again      | volta 3 se Z = 0
    8      => x"0E000",  -- | B   fim        | fim: salta para si mesmo
    others => x"00000"
  );
begin
  outInst <= MEMORY(to_integer(unsigned(inAddr)));
end Arch;

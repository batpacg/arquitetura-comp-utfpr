--
-- Título       : Banco de registradores de 20 bits (estilo Mips)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--

library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;
use work.types.all;

entity RegFile is
  port(
    inRegASel  : in  std_logic_vector(3 downto 0);
    inRegBSel  : in  std_logic_vector(3 downto 0);
    inRegWSel  : in  std_logic_vector(3 downto 0);
    inRegWVal  : in  std_logic_vector(19 downto 0);
    inRegWE    : in  std_logic;
    inClk      : in  std_logic;
    inRst      : in  std_logic;
    outRegAVal : out std_logic_vector(19 downto 0);
    outRegBVal : out std_logic_vector(19 downto 0);
    outRegs    : out logic_vector_vector(15 downto 0)
  );
end entity;

architecture Arch of RegFile is
  component Reg20 is
    port(
      inVal  : in  std_logic_vector(19 downto 0);
      inCLK  : in  std_logic;
      inRST  : in  std_logic;
      inWE   : in  std_logic;
      outVal : out std_logic_vector(19 downto 0)
    );
  end component;
  component Mux16 is
    port(
      inA  : in  logic_vector_vector(15 downto 0);
      inS  : in  std_logic_vector(3 downto 0);
      outX : out std_logic_vector(19 downto 0)
    );
  end component;
  component Dec16 is
    port(
      inA  : in  std_logic_vector(3  downto 0);
      outX : out std_logic_vector(15 downto 0)
    );
  end component;
  signal sigDec16 :    std_logic_vector(15 downto 0);
  signal sigAnd16 :    std_logic_vector(15 downto 0);
  signal sigR16   : logic_vector_vector(15 downto 0);
begin
  Dec : Dec16 port map(
    inA  => inRegWSel,
    outX => sigDec16
  );

  sigAnd16 <= sigDec16 and (15 downto 0 => inRegWE);

  sigR16(0) <= (others => '0');
  GenRegs : for idx in 0 to 15 generate
    Reg : Reg20 port map(
      inVal  => inRegWVal,
      inClk  => inCLK,
      inRst  => inRST,
      inWE   => sigAnd16(idx),
      outVal => sigR16(idx)
    );
  end generate;

  MuxRegA : Mux16 port map(
    inA  => sigR16,
    inS  => inRegASel,
    outX => outRegAVal
  );
  MuxRegB : Mux16 port map(
    inA  => sigR16,
    inS  => inRegBSel,
    outX => outRegBVal
  );

  outRegs <= sigR16;
end Arch;

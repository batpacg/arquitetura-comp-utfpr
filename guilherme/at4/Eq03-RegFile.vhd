--
-- Título       : Banco de registradores de 20 bits (estilo Mips)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- https://stackoverflow.com/questions/19942067/writing-a-register-file-in-vhdl
-- https://www.fpgatutorial.com/vhdl-types-and-conversions/
-- https://stackoverflow.com/questions/62387433/best-way-to-port-map-to-multiple-entities
-- https://vhdlwhiz.com/generate-statement/
--

-- library ieee;
-- use ieee.std_logic_1164.all;
--
-- package types is
--   type logic_vector_vector is array (natural range <>) of std_logic_vector(19 downto 0);
-- end package;

library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;
use work.types.all;

entity RegFile is
  port(
    inRegASel   : in std_logic_vector(3 downto 0);
    inRegBSel   : in std_logic_vector(3 downto 0);
    inRegWSel   : in std_logic_vector(3 downto 0);
    inRegWVal  : in std_logic_vector(19 downto 0);
    inRegWE  : in std_logic;
    inClk  : in std_logic;
    inRst  : in std_logic;
    outRegAVal : out std_logic_vector(19 downto 0);
    outRegBVal : out std_logic_vector(19 downto 0)
  );
end entity;

architecture Arch of RegFile is
  component Reg20 is
    port(
      inD   : in  std_logic_vector(19 downto 0);
      inCLK : in  std_logic;
      inRST : in  std_logic;
      inWE  : in  std_logic;
      outQ  : out std_logic_vector(19 downto 0)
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
  signal sigDec   :    std_logic_vector(15 downto 0);
  signal sigAnd   :    std_logic_vector(15 downto 0);
  signal sigR     : logic_vector_vector(15 downto 0);
begin
  Dec : Dec16 port map(
    inA  => inRegWSel,
    outX => sigDec
  );
  sigAnd <= sigDec and (15 downto 0 => inRegWE);

  sigR(0) <= (others => '0');
  Gen_Regs : for idx in 1 to 15 generate
    Reg : Reg20 port map(
      inD   => inRegWVal,
      inCLK => inCLK,
      inRST => inRST,
      inWE  => sigAnd(idx),
      outQ  => sigR(idx)
    );
  end generate;

  Mux_inst1 : Mux16 port map(
    inA  => sigR,
    inS  => inRegASel,
    outX => outRegAVal
  );
  Mux_inst2 : Mux16 port map(
    inA  => sigR,
    inS  => inRegBSel,
    outX => outRegBVal
  );
end Arch;

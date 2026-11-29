--
-- Título       : ULA + Banco de Registradores
--
-- Autor(es)[RA]: Guilherme Pacheco Batista [2404753]
--                Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;
use work.types.all;

entity ULARegs is
  port(
    -- Enable Constant. Para o MUX.
    inConstE : in std_logic;
    inConst  : in std_logic_vector(19 downto 0);
    -- RegFile
    inRegASel     : in std_logic_vector(3 downto 0);
    inRegBSel     : in std_logic_vector(3 downto 0);
    inRegWSel     : in std_logic_vector(3 downto 0);
    inRegWE    : in std_logic;
    inClk    : in std_logic;
    inRst    : in std_logic;
    outRegAVal   : out std_logic_vector(19 downto 0);
    outRegBVal   : out std_logic_vector(19 downto 0);
    -- Ula
    inOP     : in std_logic_vector(1 downto 0);
    outFlags : out std_logic_vector(1 downto 0)
  );
end entity;

architecture Arch of ULARegs is
  component Mux2 is
    port(
      inA  : in  std_logic_vector(19 downto 0);
      inB  : in  std_logic_vector(19 downto 0);
      inS  : in  std_logic;
      outX : out std_logic_vector(19 downto 0)
    );
  end component;
  component RegFile is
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
  end component;
  component Ula is
    port(
      inOP  : in  std_logic_vector(1  downto 0);
      inA   : in          unsigned(19 downto 0);
      inB   : in          unsigned(19 downto 0);
      outR  : out         unsigned(19 downto 0);
      outZ  : out                     std_logic;
      outLT : out                     std_logic
    );
  end component;
  signal s_RegFile_WD3 : unsigned(19 downto 0);
  signal s_RegFile_RD1 : std_logic_vector(19 downto 0);
  signal sigRegB: std_logic_vector(19 downto 0);
  signal s_Mux_Const : std_logic_vector(19 downto 0);
begin
  RegFile_inst : RegFile port map(
    inRegASel   => inRegASel,
    inRegBSel   => inRegBSel,
    inRegWSel   => inRegWSel,
    inRegWVal  => std_logic_vector(s_RegFile_WD3),
    inRegWE  => inRegWE,
    inClk  => inClk,
    inRst  => inRst,
    outRegAVal => s_RegFile_RD1,
    outRegBVal => sigRegB
  );
  Mux_inst : Mux2 port map(
    inA  => sigRegB,
    inB  => inConst,
    inS  => inConstE,
    outX => s_Mux_Const
  );
  Ula_inst : Ula port map(
    inOP  => inOP,
    inA   => unsigned(s_RegFile_RD1),
    inB   => unsigned(s_Mux_Const),
    outR  => s_RegFile_WD3,
    outZ  => outFlags(0),
    outLT => outFlags(1)
  );
  outRegAVal <= s_RegFile_RD1;
  outRegBVal <= sigRegB;
end Arch;

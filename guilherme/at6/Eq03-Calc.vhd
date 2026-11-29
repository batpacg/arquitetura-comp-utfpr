--
-- Título        : Calculadora Programável
-- Autor(es)[RA] : Guilherme Pacheco Batista [2404753]
--                 Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- = Declaração Principal ======================================================

entity Calc is
  port(
    inClk    : in  std_logic;
    inRst    : in  std_logic;
    outAddr  : out std_logic_vector(6  downto 0);
    outInst  : out std_logic_vector(19 downto 0);
    outState : out std_logic
    outRegAVal : out std_logic_vector(19 downto 0);
    outRegBVal : out std_logic_vector(19 downto 0)
  );
end entity;

-- = Comportamento =============================================================

architecture Arch of Calc is

  -- -- Componentes ------------------------------------------------------------
  component Rom is
    port(
      inAddr  : in  std_logic_vector(6  downto 0);
      outInst : out std_logic_vector(19 downto 0)
    );
  end component;

  component ProgramCounter is
    port(
      inClk     : in  std_logic;
      inRst     : in  std_logic;
      inJmpAddr : in  std_logic_vector(6 downto 0);
      inDoInc   : in  std_logic;
      inDoJmp   : in  std_logic;
      outAddr   : out std_logic_vector(6 downto 0)
    );
  end component;

  component ControlUnit is
    port(
      inClk    : in  std_logic;
      inRst    : in  std_logic;
      inInst   : in  std_logic_vector(19 downto 0);
      outState : out std_logic
      --
      outDoInc : out std_logic;
      outDoJmp : out std_logic;
      outJmpAddr : out std_logic_vector(6 downto 0);
      -- Para controlar o RegFile
      outRegASel : out std_logic_vector(3 downto 0);
      outRegBSel : out std_logic_vector(3 downto 0);
      outRegWSel : out std_logic_vector(3 downto 0);
      -- Para controlar a saída da Ula
      outConst : out std_logic_vector(19 downto 0);
      outConstE : out std_logic;
    );
  end component;

  component Ula is
    port(
      inOp  : in  std_logic_vector(1  downto 0);
      inA   : in  std_logic_vector(19 downto 0);
      inB   : in  std_logic_vector(19 downto 0);
      outR  : out std_logic_vector(19 downto 0);
      outZ  : out std_logic;
      outLT : out std_logic
    );
  end component;

  component RegFile is
    port(
      inRegASel  : in  std_logic_vector(3 downto 0);
      inRegBSel  : in  std_logic_vector(3 downto 0);
      inRegWSel  : in  std_logic_vector(3 downto 0);
      inRegWVal  : in  std_logic_vector(19 downto 0);
      inRegWE    : in  std_logic;
      inClk      : in  std_logic;
      inRst      : in  std_logic;
      outRegAVal : out std_logic_vector(19 downto 0);
      outRegBVal : out std_logic_vector(19 downto 0)
    );
  end component;

  component Mux2 is
    port(
      inA  : in  std_logic_vector(19 downto 0);
      inB  : in  std_logic_vector(19 downto 0);
      inS  : in  std_logic;
      outX : out std_logic_vector(19 downto 0)
    );
  end component;

  -- -- Sinais -----------------------------------------------------------------

  -- ControlUnit
  signal sigAddr  : std_logic_vector(6  downto 0);
  signal sigInst  : std_logic_vector(19 downto 0);
  signal sigDoInc : std_logic;
  signal sigDoJmp : std_logic;
  signal sigJmpAddr : std_logic_vector(6 downto 0);
  signal sigConst : std_logic_vector(19 downto 0);
  signal sigConstE : std_logic;

  -- RegFile
  signal sigRegASel : std_logic_vector(3  downto 0);
  signal sigRegBSel : std_logic_vector(3  downto 0);
  signal sigRegWE   : std_logic;
  signal sigRegWSel : std_logic_vector(3  downto 0);
  signal sigRegWVal : std_logic_vector(19 downto 0);

  -- Ula
  signal sigUlaOp : std_logic_vector(1 downto 0);
  signal sigUlaA : std_logic_vector(19 downto 0);
  signal sigUlaB : std_logic_vector(19 downto 0);
  signal sigUlaR : std_logic_vector(19 downto 0);
  signal sigUlaFlags : std_logic_vector(1 downto 0);

begin

  -- -- Roteamento -------------------------------------------------------------

  -- ... ControlUnit ...........................................................
  ControlUnit0 : ControlUnit port map(
    inClk    => inClk,
    inRst    => inRst,
    inInst   => sigInst,
    outState => outState
    -- Para controlar o ProgramCounter
    outDoInc => sigDoInc,
    outDoJmp => sigDoJmp,
    outJmpAddr => sigJmpAddr,
    -- Para controlar o RegFile
    outRegASel => sigRegASel,
    outRegBSel => sigRegBSel,
    outRegWSel => sigRegWSel,
    -- Para controlar a saída da Ula
    outConst => sigConst,
    outConstE => sigConstE,
  );
  -- ...........................................................................

  -- ... ProgramCounter e Rom ..................................................
  ProgramCounter0 : ProgramCounter port map(
    inClk     => inClk,
    inRst     => inRst,
    inJmpAddr => sigJmpAddr,
    inDoInc   => sigDoInc,
    inDoJmp   => sigDoJmp,
    outAddr   => sigAddr
  );
  Rom0 : Rom port map(
    inAddr  => sigAddr,
    outInst => sigInst
  );
  -- ...........................................................................

  -- ... Ula e RegFile .........................................................
  -- No local de usar a saída da ULA como o valor a ser escrito, usar a
  -- constante gerada a partir da instrução que veio do ControlUnit, caso seja
  -- instrução por constante.
  Ula0 : Ula port map(
    inOp  => sigUlaOp,
    inA   => sigUlaA,
    inB   => sigUlaB,
    outR  => sigUlaR,
    outZ  => sigUlaFlags(0),
    outLT => sigUlaFlags(1)
  );
  MuxConst : Mux2 port map(
    inA  => sigConst,
    inB  => sigUlaR,
    inS  => sigConstE,
    outX => sigRegWVal
  );
  RegFile0 : RegFile port map(
    inRegASel  => sigRegASel,
    inRegBSel  => sigRegBSel,
    inRegWSel  => sigRegWSel,
    inRegWVal  => sigRegWVal,
    inRegWE    => sigRegWE,
    inClk      => inClk,
    inRst      => inRst,
    outRegAVal => outRegAVal,
    outRegBVal => outRegBVal
  );
  -- ...........................................................................

  -- -- Saídas -----------------------------------------------------------------
  outAddr <= sigAddr;
  outInst <= sigInst;

end architecture;

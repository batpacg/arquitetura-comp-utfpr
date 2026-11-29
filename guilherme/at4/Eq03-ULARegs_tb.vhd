--
-- Título       : Test Bench da ULA + Banco de Registradores
--
-- Autor(es)[RA]: Guilherme Pacheco Batista [2404753]
--                Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ULARegs_tb is
end entity;

architecture Test of ULARegs_tb is
  component ULARegs is
    port(
      inConstE : in std_logic;                     -- Enable Constant. Para o MUX.
      inConst  : in std_logic_vector(19 downto 0);
      -- RegFile
      inRegASel : in std_logic_vector(3 downto 0);
      inRegBSel : in std_logic_vector(3 downto 0);
      inRegWSel : in std_logic_vector(3 downto 0);
      inRegWE   : in std_logic;
      inClk     : in std_logic;
      inRst     : in std_logic;
      outRegAVal    : out std_logic_vector(19 downto 0);
      outRegBVal    : out std_logic_vector(19 downto 0);
      -- Ula
      inOP     : in std_logic_vector(1 downto 0);
      outFlags : out std_logic_vector(1 downto 0)
    );
  end component;
  signal sigConstE : std_logic;
  signal sigConst  : std_logic_vector(19 downto 0);
  signal sigRegASel     : std_logic_vector(3 downto 0);
  signal sigRegBSel     : std_logic_vector(3 downto 0);
  signal sigRegOSel     : std_logic_vector(3 downto 0);
  signal sigRegOWE    : std_logic;
  signal sigClk    : std_logic;
  signal sigRst    : std_logic;
  signal sigOP     : std_logic_vector(1 downto 0);
  signal sigRegAVal   : std_logic_vector(19 downto 0);
  signal sigRegBVal   : std_logic_vector(19 downto 0);
  signal s_outFlags : std_logic_vector(1 downto 0);
begin
  UUT : component ULARegs port map(
      inConstE => sigConstE,
      inConst  => sigConst,
      -- RegFile
      inRegASel  => sigRegASel,
      inRegBSel  => sigRegBSel,
      inRegWSel  => sigRegOSel,
      inRegWE   => sigRegOWE,
      inClk      => sigClk,
      inRst      => sigRst,
      outRegAVal => sigRegAVal,
      outRegBVal => sigRegBVal,
      -- Ula
      inOP     => sigOP,
      outFlags =>s_outFlags 
  );
  process begin
    sigClk    <= '0';
    sigConstE <= '0';
    sigConst  <= (others => '0');
    sigRegASel     <= (others => '0');
    sigRegBSel     <= (others => '0');
    sigRegOSel     <= (others => '0');
    sigRegOWE    <= '0';
    sigOP     <= "00";

    sigRst    <= '1';

    wait for 10 ns;
    sigClk    <= '1';
    wait for 10 ns;
    sigClk    <= '0';

    sigRst    <= '0';

    -- -------------------------------------------------------------------------
    -- Inserir RA trucando do Guilherme

    sigOP     <= "00";
    sigRegASel     <= "0000";
    sigRegBSel     <= "1010";
    sigRegOSel     <= "1010";
    sigRegOWE    <= '1';
    sigConstE <= '1';
    sigConst  <= std_logic_vector(to_unsigned(240, 20));

    wait for 10 ns;
    sigClk    <= '1';
    wait for 10 ns;
    sigClk    <= '0';

    -- -------------------------------------------------------------------------
    -- Inserir RA trucando do Ramon

    sigOP     <= "00";
    sigRegASel     <= "0000";
    sigRegBSel     <= "1011";
    sigRegOSel     <= "1011";
    sigRegOWE    <= '1';
    sigConstE <= '1';
    sigConst  <= std_logic_vector(to_unsigned(202, 20));

    wait for 10 ns;
    sigClk    <= '1';
    wait for 10 ns;
    sigClk    <= '0';

    -- -------------------------------------------------------------------------
    -- Multiplicação

    sigOP     <= "10";
    sigRegASel     <= "1010";
    sigRegBSel     <= "1011";
    sigRegOSel     <= "1100";
    sigRegOWE    <= '1';
    sigConstE <= '0';
    sigConst  <= (others => '0');

    wait for 10 ns;
    sigClk    <= '1';
    wait for 10 ns;
    sigClk    <= '0';

    -- -------------------------------------------------------------------------
    -- Checa 1

    sigOP     <= "00";
    sigRegASel     <= "1100";
    sigRegBSel     <= "1010";
    sigRegOSel     <= "0000";
    sigRegOWE    <= '0';
    sigConstE <= '0';
    sigConst  <= (others => '0');

    wait for 10 ns;
    sigClk    <= '1';
    wait for 10 ns;
    sigClk    <= '0';

    -- -------------------------------------------------------------------------
    -- Checa 1

    sigOP     <= "00";
    sigRegASel     <= "1100";
    sigRegBSel     <= "1011";
    sigRegOSel     <= "0000";
    sigRegOWE    <= '0';
    sigConstE <= '0';
    sigConst  <= (others => '0');

    wait for 10 ns;
    sigClk    <= '1';
    wait for 10 ns;
    sigClk    <= '0';

    -- -------------------------------------------------------------------------

    wait;
  end process;

  -- Reset explícito
  -- Colocar RA's truncados em R10 & R11
  -- Realizar multiplicação e colocar resultado em R12
  -- Verificar o overflow por SW
end architecture;

--
-- Título        : Test Bench da Calculadora Programável
-- Autor(es)[RA] : Guilherme Pacheco Batista [2404753]
--                 Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Calc_tb is
end entity;

architecture Test of Calc_tb is

  constant PERIOD : time := 20 ns;

  component Calc is
    port(
      inClk    : in  std_logic;
      inRst    : in  std_logic;
      outAddr  : out std_logic_vector(6  downto 0);
      outInst  : out std_logic_vector(19 downto 0);
      outState : out std_logic
    );
  end component;

  signal sigClk   : std_logic := '0';
  signal sigRst   : std_logic := '0';
  signal sigAddr  : std_logic_vector(6  downto 0);
  signal sigInst  : std_logic_vector(19 downto 0);
  signal sigState : std_logic;

  signal sigEnd : boolean := false;

begin

  UUT : component Calc port map(
    inClk    => sigClk,
    inRst    => sigRst,
    outAddr  => sigAddr,
    outInst  => sigInst,
    outState => sigState
  );

  -- Gerador de clock: bordas de subida em 10 ns, 30 ns, 50 ns, ...
  sigClk <= not sigClk after PERIOD / 2 when not sigEnd else '0';

  process begin

    -- Reset explicito: PC em 0 e maquina de estados em BUSCA.
    sigRst <= '1';
    -- Cobre uma borda de subida com o reset ativo.
    wait for 25 ns;
    sigRst <= '0';

    -- Tres voltas do laco infinito (24 ciclos por volta), com uma folga.
    wait for 75 * PERIOD;

    sigEnd <= true;
    wait;
  end process;

end architecture;

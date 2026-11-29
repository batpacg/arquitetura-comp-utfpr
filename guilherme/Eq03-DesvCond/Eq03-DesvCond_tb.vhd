--
-- Título       : Test Bench do processador com desvio condicional
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- O circuito so' tem duas entradas, clock e reset: o test bench aplica um
-- reset explicito e deixa o programa gravado na ROM rodar.
--
-- O generic g_PROG escolhe o programa, e pode ser trocado na linha de comando
-- do GHDL sem recompilar nada:
--
--   ghdl -r DesvCond_tb --wave=Eq03-DesvCond.ghw              (multiplicacao)
--   ghdl -r DesvCond_tb -gg_PROG=1 --wave=Eq03-Overflow.ghw   (overflow)
--
-- Programa 0 - multiplicacao 5 x 7 por software. O que deve ser visto:
--   R4 = 5 e R5 = 7 carregados no inicio;
--   R3 (contador) indo de 1 a 5;
--   R2 (resultado) passando por 7, 14, 21, 28 e 35;
--   R1 guardando a soma anterior a cada volta;
--   ao fim, o PC parado no endereco 11, em laco infinito, com R2 = 35.
--
-- Programa 1 - mesma rotina com parcela 2^19. Na segunda volta a soma estoura
-- os 20 bits, R2 fica menor que R1, a flag LT acende, o desvio condicional e'
-- tomado e o PC para no endereco 32, no laco de overflow.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DesvCond_tb is
  generic(
    g_PROG : natural := 0
  );
end entity;

architecture Test of DesvCond_tb is

  constant c_PERIODO : time := 20 ns;

  component DesvCond is
    generic(
      g_PROG : natural := 0
    );
    port(
      inCLK     : in  std_logic;
      inRST     : in  std_logic;
      outESTADO : out std_logic_vector(1  downto 0);
      outPC     : out std_logic_vector(7  downto 0);
      outINSTR  : out std_logic_vector(11 downto 0);
      outULA_A  : out std_logic_vector(19 downto 0);
      outULA_B  : out std_logic_vector(19 downto 0);
      outULA_R  : out std_logic_vector(19 downto 0);
      outFLAG_Z : out std_logic;
      outFLAG_LT: out std_logic;
      outR1     : out std_logic_vector(19 downto 0);
      outR2     : out std_logic_vector(19 downto 0);
      outR3     : out std_logic_vector(19 downto 0);
      outR4     : out std_logic_vector(19 downto 0);
      outR5     : out std_logic_vector(19 downto 0);
      outR6     : out std_logic_vector(19 downto 0);
      outR7     : out std_logic_vector(19 downto 0)
    );
  end component;

  signal s_inCLK      : std_logic := '0';
  signal s_inRST      : std_logic := '0';
  signal s_outESTADO  : std_logic_vector(1  downto 0);
  signal s_outPC      : std_logic_vector(7  downto 0);
  signal s_outINSTR   : std_logic_vector(11 downto 0);
  signal s_outULA_A   : std_logic_vector(19 downto 0);
  signal s_outULA_B   : std_logic_vector(19 downto 0);
  signal s_outULA_R   : std_logic_vector(19 downto 0);
  signal s_outFLAG_Z  : std_logic;
  signal s_outFLAG_LT : std_logic;
  signal s_outR1      : std_logic_vector(19 downto 0);
  signal s_outR2      : std_logic_vector(19 downto 0);
  signal s_outR3      : std_logic_vector(19 downto 0);
  signal s_outR4      : std_logic_vector(19 downto 0);
  signal s_outR5      : std_logic_vector(19 downto 0);
  signal s_outR6      : std_logic_vector(19 downto 0);
  signal s_outR7      : std_logic_vector(19 downto 0);

  signal s_fim : boolean := false;

begin

  UUT : component DesvCond
    generic map(g_PROG => g_PROG)
    port map(
      inCLK     => s_inCLK,
      inRST     => s_inRST,
      outESTADO => s_outESTADO,
      outPC     => s_outPC,
      outINSTR  => s_outINSTR,
      outULA_A  => s_outULA_A,
      outULA_B  => s_outULA_B,
      outULA_R  => s_outULA_R,
      outFLAG_Z => s_outFLAG_Z,
      outFLAG_LT=> s_outFLAG_LT,
      outR1     => s_outR1,
      outR2     => s_outR2,
      outR3     => s_outR3,
      outR4     => s_outR4,
      outR5     => s_outR5,
      outR6     => s_outR6,
      outR7     => s_outR7
    );

  -- Gerador de clock: bordas de subida em 10 ns, 30 ns, 50 ns, ...
  s_inCLK <= not s_inCLK after c_PERIODO / 2 when not s_fim else '0';

  process begin

    -- Reset explicito: PC em zero, banco e flags zerados, UC no estado BUSCA.
    s_inRST <= '1';
    wait for 25 ns;          -- cobre uma borda de subida com o reset ativo
    s_inRST <= '0';

    -- Tempo suficiente para rodar o laco inteiro e ainda mostrar o processador
    -- parado no laco infinito do fim (cada instrucao leva tres ciclos).
    wait for 250 * c_PERIODO;

    s_fim <= true;
    wait;
  end process;

end architecture;

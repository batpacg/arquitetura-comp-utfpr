--
-- Título       : Test Bench da Calculadora Programavel
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- O circuito so' tem duas entradas, clock e reset: o test bench aplica um
-- reset explicito e deixa o programa gravado na ROM rodar.
--
-- O que deve ser visto na forma de onda (valores em decimal):
--
--   end. 0  ADDI R4, R0, 4   R4 passa a valer 4
--   end. 1  ADDI R5, R0, 6   R5 passa a valer 6
--   end. 2  ADD  R6, R4, R5  R6 <- 10 na primeira passagem
--   end. 3  SUBI R6, R6, 2   R6 <- 8
--   end. 4  JMP  15          PC pula de 4 para 15
--   end.15  ADD  R4, R6, R0  R4 <- 8
--   end.16  DIVI R7, R6, 3   R7 <- 8/3 = 2
--   end.17  JMP  2           PC volta para 2
--
-- Nas passagens seguintes os valores crescem: R6 = 14 e R7 = 4, depois
-- R6 = 18 e R7 = 5, e assim por diante.
--
-- Cada instrucao leva tres ciclos de clock, um por estado da UC, e tanto a
-- escrita no banco quanto o avanco do PC acontecem na borda do estado EXECUTA.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Calc_tb is
end entity;

architecture Test of Calc_tb is

  constant c_PERIODO : time := 20 ns;

  component Calc is
    port(
      inCLK     : in  std_logic;
      inRST     : in  std_logic;
      outESTADO : out std_logic_vector(1  downto 0);
      outPC     : out std_logic_vector(7  downto 0);
      outINSTR  : out std_logic_vector(11 downto 0);
      outULA_A  : out std_logic_vector(19 downto 0);
      outULA_B  : out std_logic_vector(19 downto 0);
      outULA_R  : out std_logic_vector(19 downto 0);
      outR4     : out std_logic_vector(19 downto 0);
      outR5     : out std_logic_vector(19 downto 0);
      outR6     : out std_logic_vector(19 downto 0);
      outR7     : out std_logic_vector(19 downto 0)
    );
  end component;

  signal s_inCLK     : std_logic := '0';
  signal s_inRST     : std_logic := '0';
  signal s_outESTADO : std_logic_vector(1  downto 0);
  signal s_outPC     : std_logic_vector(7  downto 0);
  signal s_outINSTR  : std_logic_vector(11 downto 0);
  signal s_outULA_A  : std_logic_vector(19 downto 0);
  signal s_outULA_B  : std_logic_vector(19 downto 0);
  signal s_outULA_R  : std_logic_vector(19 downto 0);
  signal s_outR4     : std_logic_vector(19 downto 0);
  signal s_outR5     : std_logic_vector(19 downto 0);
  signal s_outR6     : std_logic_vector(19 downto 0);
  signal s_outR7     : std_logic_vector(19 downto 0);

  signal s_fim : boolean := false;

begin

  UUT : component Calc port map(
    inCLK     => s_inCLK,
    inRST     => s_inRST,
    outESTADO => s_outESTADO,
    outPC     => s_outPC,
    outINSTR  => s_outINSTR,
    outULA_A  => s_outULA_A,
    outULA_B  => s_outULA_B,
    outULA_R  => s_outULA_R,
    outR4     => s_outR4,
    outR5     => s_outR5,
    outR6     => s_outR6,
    outR7     => s_outR7
  );

  -- Gerador de clock: bordas de subida em 10 ns, 30 ns, 50 ns, ...
  s_inCLK <= not s_inCLK after c_PERIODO / 2 when not s_fim else '0';

  process begin

    -- Reset explicito: PC em zero, banco zerado e UC no estado BUSCA.
    s_inRST <= '1';
    wait for 25 ns;          -- cobre uma borda de subida com o reset ativo
    s_inRST <= '0';

    -- Tempo para a inicializacao (2 instrucoes) e quatro voltas do laco
    -- (6 instrucoes por volta), a tres ciclos por instrucao.
    wait for 100 * c_PERIODO;

    s_fim <= true;
    wait;
  end process;

end architecture;

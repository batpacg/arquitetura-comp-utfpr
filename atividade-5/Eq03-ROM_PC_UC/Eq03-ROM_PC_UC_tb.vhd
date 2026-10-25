--
-- Título       : Test Bench do ROM + PC + UC
--
-- Autor(es)[RA]: Guilherme Pacheco Batista [2404753]
--                Ramon M. P. Mariano       [2028905]
--
-- O circuito so' tem duas entradas, clock e reset, entao o test bench apenas
-- aplica um reset explicito e deixa o programa rodar.
--
-- O que deve ser visto na forma de onda:
--   - cada instrucao leva tres ciclos de clock (BUSCA, DECODIFICA, EXECUTA),
--     e o PC so' muda no fim do terceiro;
--   - o PC anda 0, 1, 2, 3 executando NOP (instrucao 000);
--   - no endereco 3 a instrucao e' 140 (JMP 64) e o PC pula para 64;
--   - o PC anda 64, 65, 66, 67 executando NOP;
--   - no endereco 67 a instrucao e' 100 (JMP 0) e o PC volta para 0.
--
-- A simulacao roda tres voltas completas desse laco infinito. Como cada volta
-- tem 8 instrucoes de 3 ciclos, sao 24 ciclos por volta.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROM_PC_UC_tb is
end entity;

architecture Test of ROM_PC_UC_tb is

  constant c_PERIODO : time := 20 ns;

  component ROM_PC_UC is
    port(
      inCLK     : in  std_logic;
      inRST     : in  std_logic;
      outPC     : out std_logic_vector(7  downto 0);
      outINSTR  : out std_logic_vector(11 downto 0);
      outESTADO : out std_logic_vector(1  downto 0)
    );
  end component;

  signal s_inCLK     : std_logic := '0';
  signal s_inRST     : std_logic := '0';
  signal s_outPC     : std_logic_vector(7  downto 0);
  signal s_outINSTR  : std_logic_vector(11 downto 0);
  signal s_outESTADO : std_logic_vector(1  downto 0);

  signal s_fim : boolean := false;

begin

  UUT : component ROM_PC_UC port map(
    inCLK     => s_inCLK,
    inRST     => s_inRST,
    outPC     => s_outPC,
    outINSTR  => s_outINSTR,
    outESTADO => s_outESTADO
  );

  -- Gerador de clock: bordas de subida em 10 ns, 30 ns, 50 ns, ...
  s_inCLK <= not s_inCLK after c_PERIODO / 2 when not s_fim else '0';

  process begin

    -- Reset explicito: PC em 0 e maquina de estados em BUSCA.
    s_inRST <= '1';
    wait for 25 ns;          -- cobre uma borda de subida com o reset ativo
    s_inRST <= '0';

    -- Tres voltas do laco infinito (24 ciclos por volta), com uma folga.
    wait for 75 * c_PERIODO;

    s_fim <= true;
    wait;
  end process;

end architecture;

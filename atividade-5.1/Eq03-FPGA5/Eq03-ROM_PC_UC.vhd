--
-- Título       : ROM + PC + UC (busca e decodificacao de instrucoes)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista [2404753]
--                Ramon M. P. Mariano       [2028905]
--
-- Junta os tres blocos do caminho de busca de instrucoes:
--
--   +--------------+   endereco   +-----+  instrucao (12 bits)
--   | ProgramCounter| -----------> | Rom | -------------+
--   +--------------+              +-----+              |
--        ^   ^                                          v
--        |   |                                   +--------------+
--        |   +----- INC / JMP / destino -------- |  MaqEstados  |
--        +-------------------------------------- |    (UC)      |
--                                                +--------------+
--
-- O PC enderecao a ROM, que devolve a instrucao de forma combinacional. A
-- maquina de estados le o opcode e decide, no estado EXECUTA, se o PC
-- incrementa (NOP) ou carrega o argumento da instrucao (JMP).
--
-- As saidas outPC e outINSTR sao as mesmas que vao para o RAMDisp na FPGA:
-- 8 bits de endereco e 12 bits de instrucao, 20 bits no total.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROM_PC_UC is
  port(
    inCLK     : in  std_logic;                     -- clock geral
    inRST     : in  std_logic;                     -- reset assincrono
    outPC     : out std_logic_vector(7  downto 0); -- endereco da instrucao
    outINSTR  : out std_logic_vector(11 downto 0); -- instrucao lida da ROM
    outESTADO : out std_logic_vector(1  downto 0)  -- estado da UC
  );
end entity;

architecture Arch of ROM_PC_UC is

  component Rom is
    port(
      inADDR  : in  std_logic_vector(6  downto 0);
      outDATA : out std_logic_vector(11 downto 0)
    );
  end component;

  component ProgramCounter is
    port(
      inCLK  : in  std_logic;
      inRST  : in  std_logic;
      inINC  : in  std_logic;
      inJMP  : in  std_logic;
      inDEST : in  std_logic_vector(7 downto 0);
      outPC  : out std_logic_vector(7 downto 0)
    );
  end component;

  component MaqEstados is
    port(
      inCLK    : in  std_logic;
      inRST    : in  std_logic;
      inOPCODE : in  std_logic_vector(3 downto 0);
      outINC   : out std_logic;
      outJMP   : out std_logic;
      outESTADO: out std_logic_vector(1 downto 0)
    );
  end component;

  signal s_PC    : std_logic_vector(7  downto 0);  -- saida do contador
  signal s_INSTR : std_logic_vector(11 downto 0);  -- instrucao lida da ROM
  signal s_INC   : std_logic;                      -- controle: incrementar
  signal s_JMP   : std_logic;                      -- controle: saltar

begin

  PC_inst : ProgramCounter port map(
    inCLK  => inCLK,
    inRST  => inRST,
    inINC  => s_INC,
    inJMP  => s_JMP,
    inDEST => s_INSTR(7 downto 0),   -- argumento da instrucao
    outPC  => s_PC
  );

  Rom_inst : Rom port map(
    inADDR  => s_PC(6 downto 0),     -- a ROM tem 128 posicoes
    outDATA => s_INSTR
  );

  UC_inst : MaqEstados port map(
    inCLK     => inCLK,
    inRST     => inRST,
    inOPCODE  => s_INSTR(11 downto 8),
    outINC    => s_INC,
    outJMP    => s_JMP,
    outESTADO => outESTADO
  );

  outPC    <= s_PC;
  outINSTR <= s_INSTR;

end Arch;

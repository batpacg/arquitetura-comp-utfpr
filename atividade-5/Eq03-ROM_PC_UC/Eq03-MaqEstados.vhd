--
-- Título       : Maquina de estados da Unidade de Controle
--
-- Autor(es)[RA]: Guilherme Pacheco Batista [2404753]
--                Ramon M. P. Mariano       [2028905]
--
-- Ciclo de instrucao em tres estados:
--
--   BUSCA (00)      : o PC aponta para a instrucao e a ROM, combinacional, ja
--                     coloca a instrucao na saida; o PC fica parado.
--   DECODIFICA (01) : o opcode e' examinado e a UC decide o que fazer no
--                     proximo estado; o PC continua parado.
--   EXECUTA (10)    : NOP -> incrementa o PC;
--                     JMP -> carrega no PC o argumento da instrucao.
--
-- Depois de EXECUTA a maquina volta para BUSCA, e o ciclo recomeca.
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MaqEstados is
  port(
    inCLK    : in  std_logic;                     -- clock geral
    inRST    : in  std_logic;                     -- reset assincrono
    inOPCODE : in  std_logic_vector(3 downto 0);  -- opcode da instrucao lida
    outINC   : out std_logic;                     -- manda o PC incrementar
    outJMP   : out std_logic;                     -- manda o PC carregar o destino
    outESTADO: out std_logic_vector(1 downto 0)   -- estado atual (para a simulacao)
  );
end entity;

architecture Arch of MaqEstados is

  -- codificacao dos estados
  constant c_BUSCA      : std_logic_vector(1 downto 0) := "00";
  constant c_DECODIFICA : std_logic_vector(1 downto 0) := "01";
  constant c_EXECUTA    : std_logic_vector(1 downto 0) := "10";

  -- opcodes reconhecidos
  constant c_NOP : std_logic_vector(3 downto 0) := x"0";
  constant c_JMP : std_logic_vector(3 downto 0) := x"1";

  signal s_estado : std_logic_vector(1 downto 0);

begin

  -- ---------------------------------------------------------------------------
  -- PARTE SINCRONA: troca de estado a cada borda de subida
  -- ---------------------------------------------------------------------------
  process(inCLK, inRST)
  begin
    if inRST = '1' then
      s_estado <= c_BUSCA;
    elsif rising_edge(inCLK) then
      case s_estado is
        when c_BUSCA      => s_estado <= c_DECODIFICA;
        when c_DECODIFICA => s_estado <= c_EXECUTA;
        when others       => s_estado <= c_BUSCA;
      end case;
    end if;
  end process;

  -- ---------------------------------------------------------------------------
  -- PARTE COMBINACIONAL: sinais de controle do PC
  -- So' sao ativados no estado EXECUTA, e apenas um deles por vez.
  -- ---------------------------------------------------------------------------
  outJMP <= '1' when s_estado = c_EXECUTA and inOPCODE  = c_JMP else '0';
  outINC <= '1' when s_estado = c_EXECUTA and inOPCODE /= c_JMP else '0';

  outESTADO <= s_estado;

end Arch;

--
-- Título       : Unidade de Controle (maquina de estados + decodificacao)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Ciclo de instrucao em tres estados:
--
--   BUSCA (00)      : o PC aponta para a instrucao e a ROM, combinacional, ja
--                     coloca a instrucao na saida; nada e' escrito.
--   DECODIFICA (01) : o opcode e' examinado; o banco de registradores ja' esta'
--                     lendo rs e rt e a ULA ja' esta' calculando.
--   EXECUTA (10)    : o resultado da ULA e' escrito no registrador destino e o
--                     PC anda: incrementa, ou carrega o destino no caso do JMP.
--
-- Os sinais de controle sao combinacionais, funcao do estado e do opcode, no
-- formato sugerido pelo enunciado (sem "if" fora do registrador de estado).
--
--   outINC  : manda o PC somar 1
--   outJMP  : manda o PC carregar o endereco da instrucao
--   outWE3  : habilita a escrita no banco de registradores
--   outSELI : '1' usa o imediato na entrada B da ULA, '0' usa o registrador rt
--   outOP   : operacao da ULA (000 soma, 001 subtracao, 100 divisao)
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UC is
  port(
    inCLK     : in  std_logic;                     -- clock geral
    inRST     : in  std_logic;                     -- reset assincrono
    inOPCODE  : in  std_logic_vector(2 downto 0);  -- opcode da instrucao lida
    outINC    : out std_logic;                     -- incrementa o PC
    outJMP    : out std_logic;                     -- carrega o destino no PC
    outWE3    : out std_logic;                     -- escreve no banco
    outSELI   : out std_logic;                     -- seleciona o imediato
    outOP     : out std_logic_vector(2 downto 0);  -- operacao da ULA
    outESTADO : out std_logic_vector(1 downto 0)   -- estado atual
  );
end entity;

architecture Arch of UC is

  -- codificacao dos estados
  constant c_BUSCA      : std_logic_vector(1 downto 0) := "00";
  constant c_DECODIFICA : std_logic_vector(1 downto 0) := "01";
  constant c_EXECUTA    : std_logic_vector(1 downto 0) := "10";

  -- opcodes (ver Eq03-ISA.txt)
  constant c_NOP  : std_logic_vector(2 downto 0) := "000";
  constant c_ADDI : std_logic_vector(2 downto 0) := "001";
  constant c_ADD  : std_logic_vector(2 downto 0) := "010";
  constant c_SUB  : std_logic_vector(2 downto 0) := "011";
  constant c_SUBI : std_logic_vector(2 downto 0) := "100";
  constant c_DIV  : std_logic_vector(2 downto 0) := "101";
  constant c_DIVI : std_logic_vector(2 downto 0) := "110";
  constant c_JMP  : std_logic_vector(2 downto 0) := "111";

  -- operacoes da ULA
  constant c_ULA_SOMA : std_logic_vector(2 downto 0) := "000";
  constant c_ULA_SUB  : std_logic_vector(2 downto 0) := "001";
  constant c_ULA_DIV  : std_logic_vector(2 downto 0) := "100";

  signal s_estado : std_logic_vector(1 downto 0);

begin

  -- ---------------------------------------------------------------------------
  -- REGISTRADOR DE ESTADO: BUSCA -> DECODIFICA -> EXECUTA -> BUSCA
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
  -- CONTROLE DO PC: so' no estado EXECUTA, e um sinal de cada vez
  -- ---------------------------------------------------------------------------
  outJMP <= '1' when s_estado = c_EXECUTA and inOPCODE  = c_JMP else '0';
  outINC <= '1' when s_estado = c_EXECUTA and inOPCODE /= c_JMP else '0';

  -- ---------------------------------------------------------------------------
  -- ESCRITA NO BANCO: todas as instrucoes aritmeticas escrevem em rd;
  -- NOP e JMP nao escrevem
  -- ---------------------------------------------------------------------------
  outWE3 <= '1' when s_estado = c_EXECUTA and inOPCODE /= c_NOP
                                          and inOPCODE /= c_JMP else '0';

  -- ---------------------------------------------------------------------------
  -- ENTRADA B DA ULA: imediato nas instrucoes terminadas em I
  -- ---------------------------------------------------------------------------
  outSELI <= '1' when inOPCODE = c_ADDI or inOPCODE = c_SUBI
                                        or inOPCODE = c_DIVI else '0';

  -- ---------------------------------------------------------------------------
  -- OPERACAO DA ULA, em funcao do opcode
  -- ---------------------------------------------------------------------------
  outOP <= c_ULA_SOMA when inOPCODE = c_ADDI or inOPCODE = c_ADD  else
           c_ULA_SUB  when inOPCODE = c_SUB  or inOPCODE = c_SUBI else
           c_ULA_DIV  when inOPCODE = c_DIV  or inOPCODE = c_DIVI else
           c_ULA_SOMA;

  outESTADO <= s_estado;

end Arch;

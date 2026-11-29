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
--   DECODIFICA (01) : o opcode e' examinado; o banco ja' esta' lendo rs e rt e
--                     a ULA ja' esta' calculando.
--   EXECUTA (10)    : o resultado da ULA e' escrito no registrador destino, as
--                     flags sao guardadas e o PC anda.
--
-- Lab 7: entrou o desvio condicional relativo (opcode BR). As instrucoes
-- aritmeticas guardam as flags da ULA no registrador de flags; o BR nao
-- escreve em registrador nem mexe nas flags, so' olha para elas e decide se o
-- PC soma o offset ou apenas incrementa.
--
--   outINC   : manda o PC somar 1
--   outJMP   : manda o PC carregar o endereco (salto absoluto)
--   outREL   : manda o PC somar 1 + offset (desvio condicional tomado)
--   outWE3   : habilita a escrita no banco de registradores
--   outWFLAG : habilita a carga do registrador de flags
--   outSELI  : '1' usa o imediato na entrada B da ULA, '0' usa o registrador rt
--   outOP    : operacao da ULA
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UC is
  port(
    inCLK     : in  std_logic;                     -- clock geral
    inRST     : in  std_logic;                     -- reset assincrono
    inOPCODE  : in  std_logic_vector(2 downto 0);  -- opcode da instrucao lida
    inCOND    : in  std_logic_vector(1 downto 0);  -- condicao do desvio
    inFLAG_Z  : in  std_logic;                     -- flag zero armazenada
    inFLAG_LT : in  std_logic;                     -- flag menor que armazenada
    outINC    : out std_logic;                     -- incrementa o PC
    outJMP    : out std_logic;                     -- salto absoluto
    outREL    : out std_logic;                     -- salto relativo
    outWE3    : out std_logic;                     -- escreve no banco
    outWFLAG  : out std_logic;                     -- guarda as flags da ULA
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

  -- opcodes (ver Eq03-ISAv2.txt)
  constant c_NOP  : std_logic_vector(2 downto 0) := "000";
  constant c_ADDI : std_logic_vector(2 downto 0) := "001";
  constant c_ADD  : std_logic_vector(2 downto 0) := "010";
  constant c_SUB  : std_logic_vector(2 downto 0) := "011";
  constant c_SUBI : std_logic_vector(2 downto 0) := "100";
  constant c_BR   : std_logic_vector(2 downto 0) := "101";
  constant c_DIVI : std_logic_vector(2 downto 0) := "110";
  constant c_JMP  : std_logic_vector(2 downto 0) := "111";

  -- condicoes do desvio
  constant c_EQ : std_logic_vector(1 downto 0) := "00";  -- flag Z = '1'
  constant c_NE : std_logic_vector(1 downto 0) := "01";  -- flag Z = '0'
  constant c_LT : std_logic_vector(1 downto 0) := "10";  -- flag LT = '1'
  constant c_GE : std_logic_vector(1 downto 0) := "11";  -- flag LT = '0'

  -- operacoes da ULA
  constant c_ULA_SOMA : std_logic_vector(2 downto 0) := "000";
  constant c_ULA_SUB  : std_logic_vector(2 downto 0) := "001";
  constant c_ULA_DIV  : std_logic_vector(2 downto 0) := "100";

  signal s_estado    : std_logic_vector(1 downto 0);
  signal s_aritmetica: std_logic;  -- instrucao que usa a ULA e escreve em rd
  signal s_condicao  : std_logic;  -- condicao do desvio satisfeita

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
  -- CLASSIFICACAO DA INSTRUCAO E TESTE DA CONDICAO
  -- ---------------------------------------------------------------------------
  s_aritmetica <= '1' when inOPCODE = c_ADDI or inOPCODE = c_ADD or
                           inOPCODE = c_SUB  or inOPCODE = c_SUBI or
                           inOPCODE = c_DIVI else '0';

  s_condicao <= inFLAG_Z      when inCOND = c_EQ else
                not inFLAG_Z  when inCOND = c_NE else
                inFLAG_LT     when inCOND = c_LT else
                not inFLAG_LT;                        -- c_GE

  -- ---------------------------------------------------------------------------
  -- CONTROLE DO PC: so' no estado EXECUTA, e um sinal de cada vez
  -- ---------------------------------------------------------------------------
  outJMP <= '1' when s_estado = c_EXECUTA and inOPCODE = c_JMP else '0';

  outREL <= '1' when s_estado = c_EXECUTA and inOPCODE = c_BR
                                          and s_condicao = '1' else '0';

  outINC <= '1' when s_estado = c_EXECUTA and inOPCODE /= c_JMP
                                          and not (inOPCODE = c_BR and
                                                   s_condicao = '1') else '0';

  -- ---------------------------------------------------------------------------
  -- ESCRITA NO BANCO E NAS FLAGS: so' as instrucoes aritmeticas
  -- ---------------------------------------------------------------------------
  outWE3   <= '1' when s_estado = c_EXECUTA and s_aritmetica = '1' else '0';
  outWFLAG <= '1' when s_estado = c_EXECUTA and s_aritmetica = '1' else '0';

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
           c_ULA_DIV  when inOPCODE = c_DIVI else
           c_ULA_SOMA;

  outESTADO <= s_estado;

end Arch;

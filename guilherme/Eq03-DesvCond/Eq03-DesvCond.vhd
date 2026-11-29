--
-- Título       : Processador com desvio condicional (lab 7)
--
-- Autor(es)[RA]: Guilherme Pacheco Batista[2404753]
--                Ramon M. P. Mariano[2028905]
--
-- Mesmo caminho de dados do lab 6, com duas adicoes:
--
--   - um registrador de flags, carregado pelas instrucoes aritmeticas, que
--     guarda o Z e o LT da ULA;
--   - o desvio condicional relativo: a UC testa a condicao da instrucao BR
--     contra as flags guardadas e, se bater, manda o PC somar 1 + offset.
--
--   PC ---> Rom ---> instrucao (12 bits)
--    ^                 |
--    |                 +--> opcode, cond --> UC --> INC / JMP / REL / WE3 /
--    |                 |                            WFLAG / SELI / OP
--    |                 +--> rd, rs, rt/imediato
--    |                 +--> offset --> extensao de sinal --> PC
--    |                            |
--    |      +------------ RegFile (16 x 20 bits) ------------+
--    |      |  RD1 = rs                       RD2 = rt       |
--    |      +------------------------------------------------+
--    |                  |                       |
--    |                  |              Mux2 (rt ou imediato)
--    |                  v                       v
--    |                +--------- ULA (20 bits) ---------+
--    |                |  resultado -> WD3 do RegFile    |
--    |                |  Z e LT -> registrador de flags |
--    |                +---------------------------------+
--    +-- destino do salto absoluto (campo de endereco da instrucao)
--
-- O generic g_PROG escolhe o programa gravado na ROM: 0 e' a multiplicacao
-- por software e 1 e' a versao que estoura e cai no laco de overflow.
--

library ieee;
use ieee.numeric_std.all;
use ieee.std_logic_1164.all;
use work.types.all;

entity DesvCond is
  generic(
    g_PROG : natural := 0                          -- 0 multiplicacao, 1 overflow
  );
  port(
    inCLK     : in  std_logic;                     -- clock geral
    inRST     : in  std_logic;                     -- reset assincrono
    outESTADO : out std_logic_vector(1  downto 0); -- estado da UC
    outPC     : out std_logic_vector(7  downto 0); -- endereco da instrucao
    outINSTR  : out std_logic_vector(11 downto 0); -- instrucao lida da ROM
    outULA_A  : out std_logic_vector(19 downto 0); -- entrada A da ULA
    outULA_B  : out std_logic_vector(19 downto 0); -- entrada B da ULA
    outULA_R  : out std_logic_vector(19 downto 0); -- saida da ULA
    outFLAG_Z : out std_logic;                     -- flag zero armazenada
    outFLAG_LT: out std_logic;                     -- flag menor que armazenada
    outR1     : out std_logic_vector(19 downto 0); -- soma anterior (s)
    outR2     : out std_logic_vector(19 downto 0); -- resultado (r)
    outR3     : out std_logic_vector(19 downto 0); -- contador (i)
    outR4     : out std_logic_vector(19 downto 0); -- quantas vezes somar
    outR5     : out std_logic_vector(19 downto 0); -- parcela
    outR6     : out std_logic_vector(19 downto 0); -- temporario das comparacoes
    outR7     : out std_logic_vector(19 downto 0)  -- nao usado pelos programas
  );
end entity;

architecture Arch of DesvCond is

  component Rom is
    generic(
      g_PROG : natural := 0
    );
    port(
      inADDR  : in  std_logic_vector(6  downto 0);
      outDATA : out std_logic_vector(11 downto 0)
    );
  end component;

  component ProgramCounter is
    port(
      inCLK    : in  std_logic;
      inRST    : in  std_logic;
      inINC    : in  std_logic;
      inJMP    : in  std_logic;
      inREL    : in  std_logic;
      inDEST   : in  std_logic_vector(7 downto 0);
      inOFFSET : in  std_logic_vector(7 downto 0);
      outPC    : out std_logic_vector(7 downto 0)
    );
  end component;

  component UC is
    port(
      inCLK     : in  std_logic;
      inRST     : in  std_logic;
      inOPCODE  : in  std_logic_vector(2 downto 0);
      inCOND    : in  std_logic_vector(1 downto 0);
      inFLAG_Z  : in  std_logic;
      inFLAG_LT : in  std_logic;
      outINC    : out std_logic;
      outJMP    : out std_logic;
      outREL    : out std_logic;
      outWE3    : out std_logic;
      outWFLAG  : out std_logic;
      outSELI   : out std_logic;
      outOP     : out std_logic_vector(2 downto 0);
      outESTADO : out std_logic_vector(1 downto 0)
    );
  end component;

  component FlagsReg is
    port(
      inCLK  : in  std_logic;
      inRST  : in  std_logic;
      inLOAD : in  std_logic;
      inZ    : in  std_logic;
      inLT   : in  std_logic;
      outZ   : out std_logic;
      outLT  : out std_logic
    );
  end component;

  component RegFile is
    port(
      inA1   : in std_logic_vector(3 downto 0);
      inA2   : in std_logic_vector(3 downto 0);
      inA3   : in std_logic_vector(3 downto 0);
      inWD3  : in std_logic_vector(19 downto 0);
      inWE3  : in std_logic;
      inCLK  : in std_logic;
      inRST  : in std_logic;
      outRD1 : out std_logic_vector(19 downto 0);
      outRD2 : out std_logic_vector(19 downto 0);
      outR1  : out std_logic_vector(19 downto 0);
      outR2  : out std_logic_vector(19 downto 0);
      outR3  : out std_logic_vector(19 downto 0);
      outR4  : out std_logic_vector(19 downto 0);
      outR5  : out std_logic_vector(19 downto 0);
      outR6  : out std_logic_vector(19 downto 0);
      outR7  : out std_logic_vector(19 downto 0)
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

  component Ula is
    port(
      inOP  : in  std_logic_vector(2  downto 0);
      inA   : in          unsigned(19 downto 0);
      inB   : in          unsigned(19 downto 0);
      outR  : out         unsigned(19 downto 0);
      outZ  : out                     std_logic;
      outLT : out                     std_logic
    );
  end component;

  -- caminho da instrucao
  signal s_PC    : std_logic_vector(7  downto 0);
  signal s_INSTR : std_logic_vector(11 downto 0);

  -- campos da instrucao
  signal s_opcode : std_logic_vector(2 downto 0);
  signal s_rd     : std_logic_vector(2 downto 0);
  signal s_rs     : std_logic_vector(2 downto 0);
  signal s_rt     : std_logic_vector(2 downto 0);
  signal s_cond   : std_logic_vector(1 downto 0);
  signal s_offset : std_logic_vector(7 downto 0);  -- offset estendido em sinal

  -- enderecos de 4 bits do banco, com o campo de 3 bits da instrucao
  signal s_A1, s_A2, s_A3 : std_logic_vector(3 downto 0);

  -- sinais de controle
  signal s_INC, s_JMP, s_REL, s_WE3, s_WFLAG, s_SELI : std_logic;
  signal s_ULAOP : std_logic_vector(2 downto 0);

  -- caminho dos dados
  signal s_RD1, s_RD2  : std_logic_vector(19 downto 0);
  signal s_imediato    : std_logic_vector(19 downto 0);
  signal s_ULA_B       : std_logic_vector(19 downto 0);
  signal s_ULA_R       : unsigned(19 downto 0);
  signal s_Z, s_LT     : std_logic;   -- flags saindo da ULA
  signal s_fZ, s_fLT   : std_logic;   -- flags armazenadas

begin

  -- ---------------------------------------------------------------------------
  -- BUSCA DA INSTRUCAO
  -- ---------------------------------------------------------------------------
  PC_inst : ProgramCounter port map(
    inCLK    => inCLK,
    inRST    => inRST,
    inINC    => s_INC,
    inJMP    => s_JMP,
    inREL    => s_REL,
    inDEST   => s_INSTR(7 downto 0),   -- campo de endereco do JMP
    inOFFSET => s_offset,
    outPC    => s_PC
  );

  Rom_inst : Rom
    generic map(g_PROG => g_PROG)
    port map(
      inADDR  => s_PC(6 downto 0),     -- a ROM tem 128 posicoes
      outDATA => s_INSTR
    );

  -- campos da instrucao
  s_opcode <= s_INSTR(11 downto 9);
  s_rd     <= s_INSTR(8 downto 6);
  s_rs     <= s_INSTR(5 downto 3);
  s_rt     <= s_INSTR(2 downto 0);
  s_cond   <= s_INSTR(8 downto 7);

  -- extensao de sinal do offset do desvio: de 7 bits para os 8 bits do PC
  s_offset <= '0' & s_INSTR(6 downto 0) when s_INSTR(6) = '0' else
              '1' & s_INSTR(6 downto 0);

  -- ---------------------------------------------------------------------------
  -- UNIDADE DE CONTROLE E REGISTRADOR DE FLAGS
  -- ---------------------------------------------------------------------------
  UC_inst : UC port map(
    inCLK     => inCLK,
    inRST     => inRST,
    inOPCODE  => s_opcode,
    inCOND    => s_cond,
    inFLAG_Z  => s_fZ,
    inFLAG_LT => s_fLT,
    outINC    => s_INC,
    outJMP    => s_JMP,
    outREL    => s_REL,
    outWE3    => s_WE3,
    outWFLAG  => s_WFLAG,
    outSELI   => s_SELI,
    outOP     => s_ULAOP,
    outESTADO => outESTADO
  );

  Flags_inst : FlagsReg port map(
    inCLK  => inCLK,
    inRST  => inRST,
    inLOAD => s_WFLAG,
    inZ    => s_Z,
    inLT   => s_LT,
    outZ   => s_fZ,
    outLT  => s_fLT
  );

  -- ---------------------------------------------------------------------------
  -- BANCO DE REGISTRADORES
  -- Os campos da instrucao tem 3 bits (R0 a R7) e o banco endereca 16
  -- registradores, entao o bit mais significativo do endereco e' zero.
  -- ---------------------------------------------------------------------------
  s_A1 <= '0' & s_rs;
  s_A2 <= '0' & s_rt;
  s_A3 <= '0' & s_rd;

  RegFile_inst : RegFile port map(
    inA1   => s_A1,
    inA2   => s_A2,
    inA3   => s_A3,
    inWD3  => std_logic_vector(s_ULA_R),
    inWE3  => s_WE3,
    inCLK  => inCLK,
    inRST  => inRST,
    outRD1 => s_RD1,
    outRD2 => s_RD2,
    outR1  => outR1,
    outR2  => outR2,
    outR3  => outR3,
    outR4  => outR4,
    outR5  => outR5,
    outR6  => outR6,
    outR7  => outR7
  );

  -- ---------------------------------------------------------------------------
  -- ENTRADA B DA ULA: registrador rt ou imediato de 3 bits
  -- ---------------------------------------------------------------------------
  s_imediato <= "00000000000000000" & s_rt;

  Mux_inst : Mux2 port map(
    inA  => s_RD2,
    inB  => s_imediato,
    inS  => s_SELI,
    outX => s_ULA_B
  );

  -- ---------------------------------------------------------------------------
  -- ULA
  -- ---------------------------------------------------------------------------
  Ula_inst : Ula port map(
    inOP  => s_ULAOP,
    inA   => unsigned(s_RD1),
    inB   => unsigned(s_ULA_B),
    outR  => s_ULA_R,
    outZ  => s_Z,
    outLT => s_LT
  );

  -- ---------------------------------------------------------------------------
  -- SAIDAS DE OBSERVACAO
  -- ---------------------------------------------------------------------------
  outPC      <= s_PC;
  outINSTR   <= s_INSTR;
  outULA_A   <= s_RD1;
  outULA_B   <= s_ULA_B;
  outULA_R   <= std_logic_vector(s_ULA_R);
  outFLAG_Z  <= s_fZ;
  outFLAG_LT <= s_fLT;

end Arch;

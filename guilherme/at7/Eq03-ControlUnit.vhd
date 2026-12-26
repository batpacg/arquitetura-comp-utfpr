--
-- Título        : Unidade de Controle
-- Autor(es)[RA] : Guilherme Pacheco Batista [2404753]
--                 Ramon M. P. Mariano       [2028905]
--

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- = Declaração ================================================================

entity ControlUnit is
  port(
    inClk    : in  std_logic;
    inRst    : in  std_logic;
    inInst   : in  std_logic_vector(19 downto 0);
    outState : out std_logic;
    -- Para o ProgramCounter.
    outDoInc : out std_logic;
    outDoJmp : out std_logic;
    outJmpAddr : out std_logic_vector(6 downto 0);
    -- Para controlar o RegFile.
    outRegASel : out std_logic_vector(3 downto 0);
    outRegBSel : out std_logic_vector(3 downto 0);
    outRegWSel : out std_logic_vector(3 downto 0);
    -- Para a Ula.
    outUlaOp : out std_logic_vector(1 downto 0);
    -- Para gerir os casos que envolvem constantes.
    outConstLoadE : out std_logic;
    outConstMathE : out std_logic;
    outConst : out std_logic_vector(19 downto 0);
    --
    inFlagE : in std_logic;
    inEQ : in std_logic;
    inLT : in std_logic
  );
end entity;

-- = Comportamento =============================================================

architecture Arch of ControlUnit is

  constant STATE_SEARCH  : std_logic := '0';
  constant STATE_DECEXEC : std_logic := '1';

  signal sigState : std_logic;

  signal sigEQ : std_logic;
  signal sigLT : std_logic;
  signal sigCond : std_logic;   -- condição do B<cond> satisfeita?

begin

  -- -- Síncrono ---------------------------------------------------------------

  process(inClk, inRst) is
  begin
    if inRst = '1' then
      sigState <= STATE_SEARCH;
      sigEQ <= '0';
      sigLT <= '0';
    elsif rising_edge(inClk) then
      if inFlagE = '1' then
        sigEQ <= inEQ;
        sigLT <= inLT;
      end if;
      case sigState is
        when STATE_SEARCH  => sigState <= STATE_DECEXEC;
        when STATE_DECEXEC => sigState <= STATE_SEARCH;
        -- Por segurança.
        when others        => sigState <= STATE_SEARCH;
      end case;
    end if;
  end process;

  -- -- Combinacional ----------------------------------------------------------

  sigCond <= sigEQ     when inInst(11 downto 8) = "0000" else -- EQ
             not sigEQ when inInst(11 downto 8) = "0001" else -- NE
             sigLT     when inInst(11 downto 8) = "1011" else -- LT
             not sigLT when inInst(11 downto 8) = "1010" else -- GE
             '0';
  outDoJmp <= '1' when sigState = STATE_DECEXEC and inInst(15 downto 11) = "11100" else -- B
              '1' when sigState = STATE_DECEXEC and inInst(15 downto 12) = "1101" and sigCond = '1' else -- B<cond>
              '0';
  outDoInc <= '1' when sigState = STATE_DECEXEC and inInst(15 downto 11) /= "11100" else
              '0';
  -- Deveria ser '(10 downto 0)', mas a ROM é pequena. Com isso, aproveito para
  -- usar o mesmo trecho (6 downto 0) nos branches condicionais e
  -- incondicionais.
  outJmpAddr <= inInst(6 downto 0) when sigState = STATE_DECEXEC and
                  (inInst(15 downto 11) = "11100" or inInst(15 downto 12) = "1101") else
                (others => '0');

  outRegASel <= '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0000000000" else -- MOV regs
                '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001100" else -- ADD regs
                '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001110" else -- ADD const
                '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001101" else -- SUB regs
                '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001111" else -- SUB const
                '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001101" else -- MUL
                '0' & inInst(5 downto 3) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001100" else -- DIV
                "0000";

  -- Quando temos instruções com constante, o registrador B não é usado.
  -- Nesses casos, o enable de const troca o valor do registrador B na entrada da Ula para a constante.
  outRegBSel <= '0' & inInst(8 downto 6) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001100" else -- ADD regs
                '0' & inInst(8 downto 6) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001101" else -- SUB regs
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001101" else -- MUL
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001100" else -- DIV
                "0000";

  outRegWSel <= '0' & inInst(10 downto 8) when sigState = STATE_DECEXEC and inInst(15 downto 11) = "00100" else -- MOV const
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0000000000" else -- MOV regs
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001100" else -- ADD regs
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001110" else -- ADD const
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001101" else -- SUB regs
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001111" else -- SUB const
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001101" else -- MUL
                '0' & inInst(2 downto 0) when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001100" else -- DIV
                "0000";
  -- 0192E => 0000 0001 1001 0010 1110
  outUlaOp <= "00" when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001100" else -- ADD regs
              "00" when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001110" else -- ADD const
              "01" when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001101" else -- SUB regs
              "01" when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001111" else -- SUB const
              "10" when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001101" else -- MUL
              "11" when sigState = STATE_DECEXEC and inInst(15 downto 6) = "0100001100" else -- DIV
               "00";

  outConstLoadE  <= '1' when sigState = STATE_DECEXEC and inInst(15 downto 11) = "00100" else -- MOV const
                    '0';

  outConstMathE  <= '1' when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001110" else -- ADD const
                    '1' when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001111" else -- SUB const
                    '0';

  -- Sign extend para 20 bits em const usando 'std_logic_vector(resize(signed(const), 20))'.
  outConst   <= std_logic_vector(resize(signed(inInst(7 downto 0)), 20)) when sigState = STATE_DECEXEC and inInst(15 downto 11) = "00100" else -- MOV const
                std_logic_vector(resize(signed(inInst(8 downto 6)), 20)) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001110" else -- ADD const
                std_logic_vector(resize(signed(inInst(8 downto 6)), 20)) when sigState = STATE_DECEXEC and inInst(15 downto 9) = "0001111" else -- SUB const
                (others => '0');

  -- Para a simulação.
  outState <= sigState;

end architecture;

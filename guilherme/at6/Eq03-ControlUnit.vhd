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
    outDoInc : out std_logic;
    outDoJmp : out std_logic;
    outJmpAddr : out std_logic_vector(6 downto 0);
    outState : out std_logic
  );
end entity;

-- = Comportamento =============================================================

architecture Arch of ControlUnit is

  constant STATE_SEARCH  : std_logic := '0';
  constant STATE_DECEXEC : std_logic := '1';

  constant OPCODE_NOP : std_logic_vector(3 downto 0) := x"0";
  constant OPCODE_JMP : std_logic_vector(3 downto 0) := x"1";

  signal sigState : std_logic;

begin

  -- -- Síncrono ---------------------------------------------------------------

  process(inClk, inRst) is
  begin
    if inRst = '1' then
      sigState <= STATE_SEARCH;
    elsif rising_edge(inClk) then
      case sigState is
        when STATE_SEARCH  => sigState <= STATE_DECEXEC;
        when STATE_DECEXEC => sigState <= STATE_SEARCH;
        -- Por segurança.
        when others        => sigState <= STATE_SEARCH;
      end case;
    end if;
  end process;

  -- -- Combinacional ----------------------------------------------------------

  outDoJmp <= '1' when sigState = STATE_DECEXEC and inInst  = OPCODE_JMP else '0';
  outDoInc <= '1' when sigState = STATE_DECEXEC and inInst /= OPCODE_JMP else '0';

  -- Para a simulação.
  outState <= sigState;

end architecture;

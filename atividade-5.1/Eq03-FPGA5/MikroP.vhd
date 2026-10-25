-- UTFPR - DAELN
-- Professor Rafael E. de Góes
-- Disciplina de Arquitetura e Organização de Computadores - ELF61
-- Arquivo TopLevel do Microprocessador para substituir o test_bech
-- versão 1.0 - 2018-10-15
-- versão 2.0 - 2019-09-07: criação do sinal 'rst_proc' que correspode à not(KEY0) e deve ser usado para o processador e RAMDisp
-- versão 3.0 - 2022-03-11: adaptação para a placa DE10-Lite
-- versão 5.0 - Equipe 3: ROM + PC + UC gravados na placa (lab 5)
--   Autores [RA]: Guilherme Pacheco Batista [2404753]
--                 Ramon Miguel Pinto Mariano [2028905]
--
--   O bloco ROM_PC_UC roda na cadencia do clk_div (10 Hz, ou 200 Hz com turbo)
--   e escreve, no endereco 127 do RAMDisp, uma palavra de 20 bits:
--     dado_in(19 downto 8) = instrucao, em hexadecimal em HEX2.HEX1.HEX0
--     dado_in( 7 downto 0) = PC,        em decimal     em HEX5.HEX4
--
--   SW9: halt   SW8: turbo   KEY0: reset
--   LED7..LED0: PC em binario
--   LED9..LED8: estado da UC (00 busca, 01 decodifica, 10 executa)

library ieee ;
use ieee.std_logic_1164.all ;
use ieee.numeric_std.all;

ENTITY MikroP IS
PORT (
		  -- sinais que sao usados no toplevel (substituem o que vinha do testbench)
		  CLK_H_HW : in std_logic;               -- PIN_N14 (50 MHz)
		  RST_HW   : in std_logic;               -- KEY0 PIN_B8

        -- sinais que sao a interface de teste no HW fisico

		  KEY1_HW:    in std_logic;				   -- KEY1 PIN_A7

		  SWITCH_HW : in unsigned (9 downto 0);   --SW9 a SW0  (PINS F15, B14, A14, A13, B12, A12, C12, D12, C11, C10)
        LED_HW    : out unsigned (9 downto 0);  -- LED9..LED0 (PINS B11, A11, D14, E14, C13, D13, B10, A10, A9, A8)

        -- displays da placa conectados na FPGA
        HEX0_HW: out std_logic_vector(6 downto 0);   -- display 7 segmentos (LSd)
        HEX1_HW: out std_logic_vector(6 downto 0);   -- display 7 segmentos
        HEX2_HW: out std_logic_vector(6 downto 0);   -- display 7 segmentos
        HEX3_HW: out std_logic_vector(6 downto 0);   -- display 7 segmentos
		  HEX4_HW: out std_logic_vector(6 downto 0);   -- display 7 segmentos
		  HEX5_HW: out std_logic_vector(6 downto 0)    -- display 7 segmentos (MSd)
	 );
END MikroP;


ARCHITECTURE LogicFunction OF MikroP IS

	COMPONENT RAMDisp is
	PORT (
				clk : in std_logic;
				endereco : in unsigned(15 downto 0);
				wr_en : in std_logic;
				dado_in : in unsigned(19 downto 0);     -- versao 3.2: 20 bits
				dado_out : out unsigned(19 downto 0);   -- versao 3.2: 20 bits

				--- sinais adicionais da RAMDisp
				-- decodificacao 7seg
				HEX0 : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);
				HEX1 : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); --(max 99)
				HEX2 : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);
				HEX3 : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);
				HEX4 : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);
				HEX5 : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);


				-- divisao de clock
				rst    : in std_logic;
				clk_h  : in std_logic;
				turbo  : in std_logic;
				halt   : in std_logic;
				clk_div: out std_logic
			);
	END COMPONENT RAMDisp;

	COMPONENT ROM_PC_UC is
	PORT (
				inCLK     : in  std_logic;
				inRST     : in  std_logic;
				outPC     : out std_logic_vector(7  downto 0);
				outINSTR  : out std_logic_vector(11 downto 0);
				outESTADO : out std_logic_vector(1  downto 0)
			);
	END COMPONENT ROM_PC_UC;

	-- Sinais do MikroP ligados a RAMDisp
	SIGNAL enderecoRAMDisp: unsigned(15 downto 0);
	SIGNAL wr_enRAMDisp: std_logic;
	SIGNAL dado_inRAMDisp: unsigned(19 downto 0);
	SIGNAL ram_out:  unsigned(19 downto 0);

	signal clk_div_s: std_logic;  -- esse é o clock divido de maneira variável pelas teclas TURBO e HALT
	signal rst_proc: std_logic;   -- esse é o reset que deve ser ligado nos blocos do processador

	-- sinais do bloco ROM + PC + UC
	signal pc_s     : std_logic_vector(7  downto 0);
	signal instr_s  : std_logic_vector(11 downto 0);
	signal estado_s : std_logic_vector(1  downto 0);


BEGIN

	RAMeDISP: RAMDisp
	PORT MAP (
					clk=>clk_div_s,
					endereco => enderecoRAMDisp,
					dado_in=> dado_inRAMDisp,
					dado_out => ram_out, -- sinal a ser ligado ao processador
					wr_en=> wr_enRAMDisp,

					HEX0=>HEX0_HW,
					HEX1=>HEX1_HW,
					HEX2=>HEX2_HW,
					HEX3=>HEX3_HW,
					HEX4=>HEX4_HW,
					HEX5=>HEX5_HW,

					halt => SWITCH_HW(9),
					turbo => SWITCH_HW(8),
					clk_h  => CLK_H_HW,
					clk_div => clk_div_s,
					rst    => rst_proc
				);

	-- Busca e decodificacao de instrucoes, na cadencia do clock dividido
	PROC: ROM_PC_UC
	PORT MAP (
					inCLK     => clk_div_s,
					inRST     => rst_proc,
					outPC     => pc_s,
					outINSTR  => instr_s,
					outESTADO => estado_s
				);

	-- Parte combincional assíncrona
	rst_proc  <= not RST_HW;

	-- Sinais ligados ao RAMDisp: escrita continua no endereco 127, que e' o
	-- endereco mapeado nos displays
	enderecoRAMDisp <= "0000000001111111"; -- endereço 127
	wr_enRAMDisp <= '1';
	dado_inRAMDisp <= unsigned(instr_s) & unsigned(pc_s);

	LED_HW(9 downto 8) <= unsigned(estado_s);  -- estado da UC
	LED_HW(7 downto 0) <= unsigned(pc_s);      -- PC em binario

END LogicFunction ;

# Arquitetura e Organização de Computadores — Equipe 3

UTFPR – DAELN · Engenharia de Computação/Eletrônica · 2026/2
Professores Rafael E. de Goes e Juliano Mourão Vieira

Laboratórios de VHDL da disciplina, construindo aos poucos os blocos de um
microprocessador de 20 bits. Cada bloco é descrito em VHDL, simulado no GHDL e,
a partir da atividade 2.1, gravado numa FPGA.

**Equipe 3**

| Integrante | RA |
|---|---|
| Guilherme Pacheco Batista | 2404753 |
| Ramon Miguel Pinto Mariano | 2028905 |

## Ferramentas

| Ferramenta | Uso | Onde está |
|---|---|---|
| GHDL | análise e simulação do VHDL | `C:\ghdl\bin` |
| GTKWave | visualização das formas de onda (`.ghw`) | junto do GHDL |
| Quartus Prime Lite 20.1 | síntese e gravação na FPGA | `C:\intelFPGA_lite\20.1` |
| Placa DE10-Lite (MAX 10, 10M50DAF484C6GES) | hardware de teste | laboratório |

## Estrutura

```
atividade-1/      Lab 1 — decoder 3x8
atividade-2/      Lab 2 — ULA de 20 bits (simulação)
atividade-2.1/    Lab 2.1 — gravação na FPGA
  Eq03-Exemplo/     tarefa 1: LEDs e displays como função das chaves
  Eq03-FPGA1/       tarefa 2: ULA de 4 bits ligada às chaves, LEDs e displays
atividade-03/     Lab 3 — banco de 16 registradores de 20 bits
guilherme/at3/    versão do Guilherme para o lab 3 (estrutural)
projeto-exemplo/  projeto original do professor, intocado
```

## Atividades

### Atividade 1 — Decoder 3x8

Decoder de 3 para 8 em lógica booleana pura, um mintermo por saída, em
[decoder3x8.vhd](atividade-1/decoder3x8.vhd). Acompanha testbench, tabela
verdade e diagrama.

### Atividade 2 — ULA de 20 bits

[Eq03-ULA.vhd](atividade-2/Eq03-ULA/Eq03-ULA.vhd): ULA combinacional de 20 bits
com 4 operações selecionadas por `inOP` (soma, subtração, multiplicação e XOR) e
as flags `outZ` (resultado zero) e `outLT` (A menor que B). Só simulação.

### Atividade 2.1 — Gravação na FPGA

Dois projetos Quartus, um por tarefa do enunciado
([uprocessador 2.1 v2.pdf](atividade-2.1/uprocessador%202.1%20v2.pdf)). Os dois
partem do projeto exemplo do professor e usam o mesmo
[displays.vhd](atividade-2.1/Eq03-FPGA1/displays.vhd), que foi reescrito: mostra
3 dígitos decimais com sinal de menos e mais 2 dígitos hexadecimais, no lugar da
tabela BCD original, que ia só até 99 e errava o 58 e o 88.

**Tarefa 1 — [Eq03-Exemplo](atividade-2.1/Eq03-Exemplo)**, LEDs e displays como
função das chaves e dos botões:

| Placa | Função |
|---|---|
| LED0 a LED2 | SW0 com SW1 em AND, OR e XOR |
| LED3 a LED5 | NOT SW2; SW3 NAND SW4; SW5 NOR SW6 |
| LED6 | maioria entre SW7, SW8 e SW9 |
| LED7 | acende com número ímpar de chaves ligadas |
| LED8 / LED9 | SW8 AND KEY0; SW9 OR KEY1 |
| HEX2..HEX0 | quantas chaves estão ligadas; com KEY1 apertado, SW7..SW0 em decimal |
| HEX3 | "-" enquanto KEY0 estiver apertado |
| HEX5 / HEX4 | SW7..SW4 e SW3..SW0 em hexadecimal |

**Tarefa 2 — [Eq03-FPGA1](atividade-2.1/Eq03-FPGA1)**, a ULA dentro da FPGA,
reduzida a 4 bits e 3 operações conforme o enunciado
([Eq03-ULA.vhd](atividade-2.1/Eq03-FPGA1/Eq03-ULA.vhd)):

| Placa | Função |
|---|---|
| SW9..SW8 | operação: `00` soma, `01` subtração, `10` multiplicação (`11` dá 0) |
| SW7..SW4 / SW3..SW0 | entrada A / entrada B |
| HEX5 / HEX4 | A e B em hexadecimal |
| HEX3 | "-" quando é subtração com A < B |
| HEX2..HEX0 | resultado em decimal |
| LED3..LED0 | resultado em binário |
| LED8 / LED9 | flag Zero / flag A<B |

Como o resultado tem 4 bits, soma e multiplicação dão a volta acima de 15: 9+8
mostra 1, e 5×4 mostra 4. Na subtração com A < B o display mostra o valor
negativo correto, e os LEDs mostram o resultado em complemento de 2.

### Atividade 3 — Banco de registradores

Banco de 16 registradores de 20 bits no estilo MIPS: duas portas de leitura
combinacionais (RD1 e RD2), uma porta de escrita síncrona (WD3/A3 com WE3),
reset assíncrono e registrador 0 fixo em zero.

A entrega está em [atividade-03/Eq03-RegFile](atividade-03/Eq03-RegFile), com os
nomes de arquivo exigidos pelo enunciado:

| Arquivo | Conteúdo |
|---|---|
| `Eq03-Dec16.vhd` | pacote de tipos e decoder 4x16, que gera os chip selects |
| `Eq03-Mux16.vhd` | multiplexador 16x1 de leitura, instanciado duas vezes |
| `Eq03-reg20its.vhd` | registrador de 20 bits com write enable e reset |
| `Eq03-RegFile.vhd` | o banco, que instancia os blocos acima |
| `Eq03-RegFile_tb.vhd` | testbench |
| `Eq03-RegFile.jpg` | estrutura interna desenhada à mão |
| `Eq03-RegFile.ghw` / `.gtkw` | simulação e configuração de visualização |
| `Eq03-MakeRegFile.bat` | script de construção |

O enunciado exige vários arquivos fonte, e permite que decoder e multiplexadores
fiquem em arquivos próprios. Cada bloco do diagrama tem o seu, e o banco só faz
as ligações entre eles.

O testbench escreve os RAs da equipe em R9, R11 e R13 e lê esses registradores
pelas duas portas. A conferência é feita pela forma de onda, no GTKWave.

A versão desta pasta vem de [guilherme/at3](guilherme/at3), que é a fonte de
verdade do lab 3. Aqui os arquivos só recebem os nomes que o enunciado pede.

## Como simular (GHDL e GTKWave)

Cada pasta de simulação traz um `makefile` e um `.bat` equivalente. Pela linha de
comando, dentro da pasta da atividade:

```sh
ghdl -a Eq03-RegFile.vhd Eq03-RegFile_tb.vhd   # analisa (todos os fontes, na ordem)
ghdl -e RegFile_tb                             # elabora
ghdl -r RegFile_tb --wave=Eq03-RegFile.ghw     # simula e grava as ondas
gtkwave Eq03-RegFile.ghw -a config.gtkw        # abre as ondas
```

A ordem de análise importa: quem é usado vem antes de quem usa. No lab 3, a
ordem é `Eq03-Dec16.vhd` (que traz o pacote de tipos), `Eq03-Mux16.vhd`,
`Eq03-reg20its.vhd`, `Eq03-RegFile.vhd` e, por último, o testbench. O
`Eq03-MakeRegFile.bat` já faz isso.

## Como compilar e gravar na FPGA (Quartus)

Pela interface: abra o `FPGAEx1-rev2.qpf` da pasta do projeto e use
Processing → Start Compilation. Pela linha de comando, dentro da pasta:

```sh
quartus_sh --flow compile FPGAEx1-rev2 -c test1
```

A compilação gera `output_files/test1.sof`. Com a placa ligada no USB, a gravação
é feita por Tools → Programmer → Start, ou por:

```sh
quartus_pgm -c USB-Blaster -m JTAG -o "p;output_files/test1.sof"
```

A gravação vai para a memória volátil: ao desligar a placa, o circuito se perde.

Os avisos da compilação são esperados: pinos de entrada sem uso (clock e botões),
saídas fixas (LEDs apagados, segmentos que nunca acendem) e a falta do arquivo
`test1.sdc`, que só faria sentido em circuito sequencial com clock.

## Entrega

Cada atividade é entregue num `.zip` com os fontes VHDL, o testbench, o `.ghw` da
simulação, o `config.gtkw`, a captura de tela do GTKWave e o diagrama do circuito
desenhado à mão.

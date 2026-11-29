@echo off
setlocal

REM Equipe 3 - sintese e simulacao do lab 7 (desvios condicionais)
REM A ordem importa: o pacote de tipos (dentro do Eq03-Dec16.vhd) e os blocos
REM vem antes do conjunto, e o test bench por ultimo.

ghdl -a Eq03-Dec16.vhd
ghdl -a Eq03-Mux16.vhd
ghdl -a Eq03-Mux2.vhd
ghdl -a Eq03-Reg20.vhd
ghdl -a Eq03-RegFile.vhd
ghdl -a Eq03-ULA.vhd
ghdl -a Eq03-Rom.vhd
ghdl -a Eq03-ProgramCounter.vhd
ghdl -a Eq03-FlagsReg.vhd
ghdl -a Eq03-UC.vhd
ghdl -a Eq03-DesvCond.vhd
ghdl -a Eq03-DesvCond_tb.vhd

ghdl -e DesvCond_tb

REM programa 0: multiplicacao por software, 5 x 7 = 35
ghdl -r DesvCond_tb --wave=Eq03-DesvCond.ghw

REM programa 1: mesma rotina com parcela grande, que estoura e aciona o LT
ghdl -r DesvCond_tb -gg_PROG=1 --wave=Eq03-Overflow.ghw

gtkwave Eq03-DesvCond.ghw -a Eq03-DesvCond.gtkw

endlocal

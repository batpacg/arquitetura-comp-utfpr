@echo off
setlocal

REM Equipe 3 - sintese e simulacao da Calculadora Programavel (lab 6)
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
ghdl -a Eq03-UC.vhd
ghdl -a Eq03-Calc.vhd
ghdl -a Eq03-Calc_tb.vhd

ghdl -e Calc_tb

ghdl -r Calc_tb --wave=Eq03-Calc.ghw

gtkwave Eq03-Calc.ghw -a Eq03-Calc.gtkw

endlocal

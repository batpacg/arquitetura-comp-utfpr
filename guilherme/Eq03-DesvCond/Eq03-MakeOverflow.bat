@echo off
setlocal

REM Equipe 3 - abre no GTKWave a simulacao do programa que estoura, para a
REM captura de tela Eq03-Overflow.jpg. Rode antes o Eq03-DesvCond.bat, que
REM gera o Eq03-Overflow.ghw.

gtkwave Eq03-Overflow.ghw -a Eq03-Overflow.gtkw

endlocal

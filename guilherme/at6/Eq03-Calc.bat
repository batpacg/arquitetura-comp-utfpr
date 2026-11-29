ghdl -a Eq03-Rom.vhd
ghdl -a Eq03-ControlUnit.vhd
ghdl -a Eq03-ProgramCounter.vhd
ghdl -a Eq03-Calc.vhd
ghdl -a Eq03-Calc_tb.vhd
ghdl -r Calc_tb --wave=Eq03-Calc.ghw
gtkwave Eq03-Calc.ghw -a Eq03-Calc.gtkw

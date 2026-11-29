all:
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
	ghdl -r DesvCond_tb --wave=Eq03-DesvCond.ghw
	ghdl -r DesvCond_tb -gg_PROG=1 --wave=Eq03-Overflow.ghw
	gtkwave Eq03-DesvCond.ghw -a Eq03-DesvCond.gtkw

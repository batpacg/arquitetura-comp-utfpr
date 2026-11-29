all:
	ghdl -a Eq03-Rom.vhd
	ghdl -a Eq03-ProgramCounter.vhd
	ghdl -a Eq03-MaqEstados.vhd
	ghdl -a Eq03-ROM_PC_UC.vhd
	ghdl -a Eq03-ROM_PC_UC_tb.vhd
	ghdl -r ROM_PC_UC_tb --wave=Eq03-ROM_PC_UC.ghw
	gtkwave Eq03-ROM_PC_UC.ghw -a Eq03-ROM_PC_UC.gtkw

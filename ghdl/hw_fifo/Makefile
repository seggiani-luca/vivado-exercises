.PHONY := work

work:
	ghdl -a --std=08 src/reg_file.vhd
	ghdl -a --std=08 src/hw_fifo.vhd
	ghdl -a --std=08 tst/tb_hw_fifo.vhd

sim:
	ghdl -e --std=08 tb_hw_fifo
	ghdl -r --std=08 tb_hw_fifo --vcd=wav.vcd

wav:
	gtkwave wave.gtkw 

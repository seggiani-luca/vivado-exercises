.PHONY := work

work:
	ghdl -a --std=08 src/reg_file.vhd
	ghdl -a --std=08 src/cam.vhd
	ghdl -a --std=08 tst/tb_cam.vhd

sim:
	ghdl -e --std=08 tb_cam
	ghdl -r --std=08 tb_cam --vcd=wav.vcd

wav:
	gtkwave wav.vcd 

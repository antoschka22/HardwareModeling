
VHDL_FILES +=\
	src/addsub4_pkg.vhd \
	src/or_gate.vhd \
	src/xor_gate.vhd \
	src/and_gate.vhd \
	src/halfadder.vhd \
	src/fulladder.vhd \
	src/addsub4.vhd \
	tb/addsub4_tb.vhd


TESTCASES += DEFAULT

DEFAULT_NAME=default
DEFAULT_DESCRIPTION="Run the addsub4 testbench on src/addsub4.vhd"
DEFAULT_TB=addsub4_tb
DEFAULT_VSIM_WAVE_FILE=addsub4_wave.do
DEFAULT_GTK_WAVE_FILE=addsub4_wave.gtkw


include ../../util/simple_flow.mk

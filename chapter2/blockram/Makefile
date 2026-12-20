LIB ?= ../../lib

include $(LIB)/math/inc.mk
include $(LIB)/ssd/inc.mk
include $(LIB)/top/inc.mk

VHDL_FILES +=\
	src/simple_dp_ram.vhd\
	tb/simple_dp_ram_tb.vhd\
	top_arch.vhd

TESTCASES += DEFAULT CHECK

DEFAULT_TB=simple_dp_ram_tb
DEFAULT_DESCRIPTION="Run the RAM testbench against the design"
DEFAULT_SIM_PRE_CMD=cp ../../../tb/debugdata_in.txt debugdata_in.txt
DEFAULT_VSIM_WAVE_FILE=wave.do
DEFAULT_GTK_WAVE_FILE=wave.gtkw

CHECK_TB=simple_dp_ram_tb
CHECK_DESCRIPTION="Check the content of the UUT dumped by the testbench after applying the stimulus"
CHECK_SIM_PRE_CMD=cp ../../../tb/debugdata_in.txt debugdata_in.txt
# Note: this command is passed through several levels of make/shell expansion
# (see util/tc.mk), so it must not contain '$' or double quotes.
CHECK_SIM_POST_CMD=\
	(echo '0: 00000000'; cat debugdata_in.txt) \
		| sort -n -t : -k 1 \
		| diff - debugdata_out.txt 2>&1 \
		&& echo 'check passed!' \
		|| echo '(postsim error): check failed!'


include ../../util/simple_flow.mk
include ../../util/quartus.mk

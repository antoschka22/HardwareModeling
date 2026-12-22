LIB ?= ../../lib

include $(LIB)/math/inc.mk
include $(LIB)/ssd/inc.mk
include $(LIB)/sync/inc.mk
include $(LIB)/top/inc.mk

VHDL_FILES +=\
	src/stopwatch.vhd\
	tb/stopwatch_tb.vhd\
	top_arch.vhd\
	conf/arch_stopwatch.vhd

TESTCASES += STOPWATCH

STOPWATCH_NAME=stopwatch
STOPWATCH_DESCRIPTION="Stopwatch testbench (your stopwatch implementation in src/stopwatch.vhd)."
STOPWATCH_TB=arch_stopwatch_cfg
STOPWATCH_VSIM_WAVE_FILE=wave.do
STOPWATCH_GTK_WAVE_FILE=wave.gtkw


# generic rule to generate the configuration files for the testbench
conf/%_stopwatch.vhd:
	@mkdir -p conf
	$(CONF_GEN) --cfg-name $*_stopwatch_cfg --entity-name stopwatch_tb --arch-name tb --inst-name uut --inst-entity-name stopwatch --inst-arch-name $* > $@

include ../../util/simple_flow.mk
include ../../util/quartus.mk

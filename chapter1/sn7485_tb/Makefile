LIB ?= ../../lib

include $(LIB)/math/inc.mk

VHDL_FILES +=\
	src/sn7485_pkg.vhd\
	src/sn7485.vhd\
	src/comp8.vhd\
	tb/sn7485_tb.vhd\
	tb/comp8_tb.vhd\
	src/sn7485_obfuscated.vhd\
	src/sn7485_arch.vhd


VHDL_FILES +=\
	conf/ref_obfuscated_sn7485.vhd\
	conf/arch_sn7485.vhd

TESTCASES += SN7485 SN7485_USER COMP8

SN7485_NAME=sn7485
SN7485_DESCRIPTION="An exhaustive testbench for the 7485 4-bit magnitude comparator (obfuscated reference)."
SN7485_TB=ref_obfuscated_sn7485_cfg
SN7485_VSIM_WAVE_FILE=sn7485_wave.do
SN7485_GTK_WAVE_FILE=sn7485_wave.gtkw

SN7485_USER_NAME=sn7485_user
SN7485_USER_DESCRIPTION="An exhaustive testbench for the 7485 4-bit magnitude comparator (user architecture in src/sn7485_arch.vhd)."
SN7485_USER_TB=arch_sn7485_cfg
SN7485_USER_VSIM_WAVE_FILE=sn7485_wave.do
SN7485_USER_GTK_WAVE_FILE=sn7485_wave.gtkw

COMP8_NAME=comp8
COMP8_DESCRIPTION="An exhaustive testbench for an 8-bit magnitude comparator (built from two 7485s)"
COMP8_TB=comp8_tb
COMP8_VSIM_WAVE_FILE=comp8_wave.do
COMP8_GTK_WAVE_FILE=comp8_wave.gtkw


include ../../util/simple_flow.mk


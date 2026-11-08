
LIB ?= ../../lib

include $(LIB)/math/inc.mk

VHDL_FILES +=\
	src/alu_pkg.vhd \
	src/alu.vhd \
	tb/alu_tb.vhd

TESTCASES += DEFAULT

DEFAULT_NAME=default
DEFAULT_DESCRIPTION="Run ALU testbench on src/alu.vhd"
DEFAULT_TB=alu_tb


include ../../util/simple_flow.mk

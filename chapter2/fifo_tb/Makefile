LIB ?= ../../lib

include $(LIB)/mem/inc.mk

VHDL_FILES +=\
	src/fifo_pkg.vhd\
	src/fifo.vhd\
	tb/fifo_tb.vhd

TESTCASES += DEFAULT

DEFAULT_NAME=default
DEFAULT_DESCRIPTION="Run the fifo_tb testbench on src/fifo.vhd (configure the FIFO with GENERICS=DEPTH=<n>,DATA_WIDTH=<m>)"
DEFAULT_TB=fifo_tb


include ../../util/simple_flow.mk

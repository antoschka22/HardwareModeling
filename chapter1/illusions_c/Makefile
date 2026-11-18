
LIB ?= ../../lib

include $(LIB)/vhdldraw/inc.mk

VHDL_FILES +=\
	src/concentric.vhd\
	src/ouchi.vhd

TESTCASES += OUCHI CONCENTRIC

CONCENTRIC_NAME=concentric
CONCENTRIC_DESCRIPTION="Run the concentric optical illusion drawing program"
CONCENTRIC_TB=concentric

OUCHI_NAME=ouchi
OUCHI_DESCRIPTION="Run the ouchi optical illusion drawing program"
OUCHI_TB=ouchi


include ../../util/simple_flow.mk

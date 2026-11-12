LIB ?= ../../lib

include $(LIB)/vhdldraw/inc.mk

VHDL_FILES += src/creative.vhd

CLEAN_FILES=*.ppm

TESTCASES += DEFAULT

DEFAULT_TB=creative
DEFAULT_DESCRIPTION="Runs the code in src/creative.vhd and provides the image in the task's root directory"
DEFAULT_SIM_POST_CMD=mv *.ppm ../../../


include ../../util/simple_flow.mk

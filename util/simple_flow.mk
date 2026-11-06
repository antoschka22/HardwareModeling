current_dir := $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST))))

all: vcompile

include $(current_dir)/colors.mk
include $(current_dir)/common.mk
include $(current_dir)/tc.mk
include $(current_dir)/vsim.mk
include $(current_dir)/ghdl.mk
include $(current_dir)/clean.mk
include $(current_dir)/help.mk


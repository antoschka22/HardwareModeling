ifndef VSIM_MK
VSIM_MK=1


VCOM_LOG=build/vsim/vcompile_log

# the _ is required because vcom stores paths relative. when this folder is copied to the testcase sim folder, the relative paths to the source files remain correct. _ basically, stands in for the testcase name
VCOM_WORK_DIR=build/vsim/_/

################################################################################
#                              COMPILATION                                     #
################################################################################

VCOM_ARGS= -O0 -check_synthesis -2008 -work work -suppress 1236

.PHONY: vcompile
vcompile: $(VCOM_LOG)

$(VCOM_LOG): $(VHDL_FILES)
	mkdir -p $(VCOM_WORK_DIR)
	@rm -f $(VCOM_LOG)
	@echo "Questa/Modelsim compilation log" > $(VCOM_LOG) # create empty compile log to avoid errors when VHDL_FILES is empty
	#vlib -dirpath $(VCOM_WORK_DIR) work | tee $(VCOM_LOG)
	cd $(VCOM_WORK_DIR);\
	for i in $(VHDL_FILES); do \
		vcom $(VCOM_ARGS) ../../../$$i | tee -a ../../../$(VCOM_LOG);\
	done
	@echo "--------------------------------------------------------------"
	@echo "--              Error and Warning Summary                   --"
	@echo "--------------------------------------------------------------"
	@cat $(VCOM_LOG) | grep 'Warning\|Error' || true
	@if [ $$(grep "** Error" $(VCOM_LOG) | wc -l) != 0 ]; then \
		rm -f $(VCOM_LOG); \
		echo "Compilation UNSUCCESSFUL"; \
		false;\
	fi

################################################################################
#                              SIMULATION                                      #
################################################################################

VSIM_ARGS= -nowlflock -msgmode both
SIM_TIME=-all
TIME_RESOLUTION = 1ps

ifneq ($(strip $(_TC_VSIM_WAVE_FILE)),)
	WAVE_OPT_ARG=do $(abspath $(_TC_VSIM_WAVE_FILE));
endif

VSIM_WORK_DIR=sim/vsim/$(_TC_NAME)/
VSIM_LOG=$(VSIM_WORK_DIR)/sim_log
VSIM_ERRORS_LOG=$(VSIM_WORK_DIR)/errors
VSIM_WARNINGS_LOG=$(VSIM_WORK_DIR)/warnings
VSIM_EXPECTED_ERRORS_LOG=$(VSIM_WORK_DIR)/expected_errors

vsim_logger=tee -a $(realpath $(VSIM_LOG))
# --silent was passed
ifneq (,$(findstring s,$(firstword -$(MAKEFLAGS))))
	vsim_logger+=>> /dev/null
endif

.PHONY: _vsim
_vsim: _vsim_finish

_vsim_setup: _check_tb_var $(_TC_SIM_VHDL_FILES) $(_TC_DEPENDENCIES)
	@$(call _print_tc_start)
	@rm -rf $(VSIM_WORK_DIR)
	@mkdir -p $(VSIM_WORK_DIR)
	@touch $(VSIM_LOG) $(VSIM_ERRORS_LOG) $(VSIM_WARNINGS_LOG) $(VSIM_EXPECTED_ERRORS_LOG)
	@echo "" | $(vsim_logger)
	@echo "using testcase output directory '$(VSIM_WORK_DIR)'" | $(vsim_logger)
	@cp -r $(VCOM_WORK_DIR)/work $(VSIM_WORK_DIR)
	@if [ -n "$(_TC_SIM_VHDL_FILES)" ]; then\
		@echo "compiling testbench dependencies" | $(vsim_logger);\
	fi
	$(if $(strip $(_TC_SIM_PRE_CMD)), cd $(VSIM_WORK_DIR) && $(_TC_SIM_PRE_CMD) | $(vsim_logger))

ifeq ($(_TC_GUI),1)
_vsim_run: _vsim_setup
	@echo "Running Questa/ModelSim simulation in GUI mode ('$(_TC_TB)')" | $(vsim_logger)
	cd $(VSIM_WORK_DIR) && vsim -do "vsim $(_TC_TB) $(VSIM_ARGS) $(addprefix -g,$(subst $(COMMA),$(SPACE),$(_TC_GENERICS))) $(VSIM_USER_ARGS) -onfinish stop;$(WAVE_OPT_ARG)run $(SIM_TIME)"
else
_vsim_run: _vsim_setup
	@echo "Running Questa/ModelSim simulation ('$(_TC_TB)')" | $(vsim_logger)
	cd $(VSIM_WORK_DIR) && vsim -c -do "vsim $(_TC_TB) $(VSIM_ARGS) $(addprefix -g,$(subst $(COMMA),$(SPACE),$(_TC_GENERICS))) $(VSIM_USER_ARGS); run $(SIM_TIME); quit" 2>&1 | $(vsim_logger)
endif

#if we expect the testcase to fail, we remove all "** Error" and "** Failure" lines from the log
_vsim_finish: _vsim_run
	$(if $(strip $(_TC_SIM_POST_CMD)), cd $(VSIM_WORK_DIR) && ( $(_TC_SIM_POST_CMD) ) | $(vsim_logger))
	@cat $(VSIM_LOG) | grep -E "# \*\* Error:|# \*\* Failure:|# \*\* Fatal:|$(ERROR_PATTERN)" >> $(VSIM_ERRORS_LOG) || true
	@if [ $(_TC_EXPECT_FAILURE) -eq 1 ]; then\
		awk '/# \*\* Error:/ {print > "$(VSIM_EXPECTED_ERRORS_LOG)"; next} {print}' $(VSIM_ERRORS_LOG) > $(VSIM_WORK_DIR)/temp.txt;\
		mv $(VSIM_WORK_DIR)/temp.txt $(VSIM_ERRORS_LOG);\
		if [ ! -s "$(strip $(VSIM_EXPECTED_ERRORS_LOG))" ]; then\
			echo "Expected an error to be reported during the testcase but got none." >> $(VSIM_ERRORS_LOG);\
		fi;\
	fi
	@cat $(VSIM_LOG) | grep -E "# \*\* Warning:" >> $(VSIM_WARNINGS_LOG) || true
	@$(call _print_tc_result,$(VSIM_ERRORS_LOG))

endif

ifndef GHDL_MK
GHDL_MK=1


GHDL_USE_ALTERA_LIB?=0

GHDL_WORK_DIR=build/ghdl/work
GHDL_VENDOR_LIB_DIR=$(abspath build/ghdl/vendor_libs)
GHDL_STD=--std=08

ifeq ($(GHDL_USE_ALTERA_LIB),1)
GHDL_ALTERA_LIB_ARGS=--ieee=synopsys -P$(GHDL_VENDOR_LIB_DIR)
_GHDL_SIM_FILTER=grep --line-buffered -v "@0ms:(assertion warning)"
else
_GHDL_SIM_FILTER=cat
endif

GHDL_IMPORT=ghdl -i --workdir=$(GHDL_WORK_DIR)
GHDL_ANALYSE=ghdl -a $(GHDL_STD) --workdir=$(GHDL_WORK_DIR) -frelaxed -Wno-shared $(GHDL_ALTERA_LIB_ARGS)
GHDL_LIB_ANALYSE=ghdl -a --std=93 --workdir=$(GHDL_WORK_DIR) --ieee=synopsys -fexplicit

QUARTUS_BIN=$(shell which quartus)
QUARTUS_BIN_DIR=$(shell dirname $(QUARTUS_BIN))
QUARTUS_LIB_DIR=$(QUARTUS_BIN_DIR)/../eda/sim_lib

GHDL_BIN=$(shell which ghdl)
GHDL_BIN_DIR=$(shell dirname $(GHDL_BIN))
GHDL_DIR=$(shell dirname $(GHDL_BIN_DIR))
GHDL_LIB_VENDORS_SCRIPT_DIR=$(GHDL_DIR)/lib/ghdl/vendors


ifeq ($(GHDL_USE_ALTERA_LIB),1)
_GHDL_WARN_BINDING=-Wno-binding
else
_GHDL_WARN_BINDING=--warn-binding
endif
GHDL_ELAB_RUN=ghdl elab-run $(_GHDL_WARN_BINDING) --workdir=. --std=08 -frelaxed $(GHDL_ALTERA_LIB_ARGS) $(_TC_TB) $(addprefix -g,$(subst $(COMMA),$(SPACE),$(_TC_GENERICS)))  $(GHDL_USER_ARGS)


# cyclone lib compilation gets stuck with vhdl2008
ifndef GHDL_USE_ALTERA_LIB
GHDL_USE_ALTERA_LIB=0
GCOMP_ALTERA_LIB_ARGS=--cyclone
else
GCOMP_ALTERA_LIB_ARGS=--vhdl2008
endif

GHDL_COMPILE_LOG=build/ghdl/compile_log
GHDL_COMPILE_ERRORS_LOG=build/ghdl/errors
GHDL_COMPILE_WARNINGS_LOG=build/ghdl/warnings

.PHONY: gcompile
gcompile: $(GHDL_WORK_DIR)


_glibs: $(GHDL_VENDOR_LIB_DIR)

$(GHDL_VENDOR_LIB_DIR):
	@echo "compiling vendor libraries" | tee -a $(GHDL_COMPILE_LOG)
	@mkdir -p $(GHDL_VENDOR_LIB_DIR)
	@$(GHDL_LIB_VENDORS_SCRIPT_DIR)/compile-intel.sh --altera $(GCOMP_ALTERA_LIB_ARGS) --source $(QUARTUS_LIB_DIR) --output $(GHDL_VENDOR_LIB_DIR) > /dev/null 2>&1

$(GHDL_WORK_DIR): $(VHDL_FILES)
	mkdir -p $(GHDL_WORK_DIR)
	@rm -f $(GHDL_COMPILE_LOG)
	@rm -f $(GHDL_COMPILE_ERRORS_LOG)
	@rm -f $(GHDL_COMPILE_WARNINGS_LOG)
	@touch $(GHDL_COMPILE_LOG) # create empty compile log to avoid errors when VHDL_FILES is empty
	@if [ $(GHDL_USE_ALTERA_LIB) -eq 1 ]; then\
		make --no-print-directory _glibs;\
	fi
	@for i in $(VHDL_FILES); do \
		echo "compiling $$i"; \
		$(GHDL_ANALYSE) $$i 2>&1 | tee -a $(GHDL_COMPILE_LOG);\
	done
	@cat $(GHDL_COMPILE_LOG) | grep -E "error:" >> $(GHDL_COMPILE_ERRORS_LOG) || true
	@cat $(GHDL_COMPILE_LOG) | grep -E "warning:" >> $(GHDL_COMPILE_WARNINGS_LOG) || true
	@if [ -s "$(strip $(GHDL_COMPILE_ERRORS_LOG))" ]; then\
		printf "$(COLOR_RED)Compilation UNSUCCESSFUL$(NO_COL)\n"; \
		rm -fr $(GHDL_WORK_DIR);\
		false; \
	fi;\

################################################################################
#                              SIMULATION                                      #
################################################################################

ifdef GHDL_WAVE_OPT
GHDL_WAVE_OPT_ARG += --read-wave-opt=$(GHDL_WAVE_OPT)
endif


GHDL_SIM_WORK_DIR=sim/ghdl/$(_TC_NAME)
GHDL_SIM_LOG=$(GHDL_SIM_WORK_DIR)/sim_log
GHDL_SIM_ERRORS_LOG=$(GHDL_SIM_WORK_DIR)/errors
GHDL_SIM_WARNINGS_LOG=$(GHDL_SIM_WORK_DIR)/warnings
GHDL_SIM_EXPECTED_ERRORS_LOG=$(GHDL_SIM_WORK_DIR)/expected_errors


ghdl_sim_logger=tee -a $(realpath $(GHDL_SIM_LOG))
# --silent was passed
ifneq (,$(findstring s,$(firstword -$(MAKEFLAGS))))
	ghdl_sim_logger+=>> /dev/null
endif

.PHONY: _gsim
_gsim: _gsim_finish

_gsim_setup: _check_tb_var $(_TC_SIM_VHDL_FILES) $(_TC_DEPENDENCIES)
	@$(call _print_tc_start)
	@rm -rf $(GHDL_SIM_WORK_DIR)
	@mkdir -p $(GHDL_SIM_WORK_DIR)
	@touch $(GHDL_SIM_LOG) $(GHDL_SIM_ERRORS_LOG) $(GHDL_SIM_WARNINGS_LOG) $(GHDL_SIM_EXPECTED_ERRORS_LOG)
	@echo "" | $(ghdl_sim_logger)
	@echo "using testcase output directory '$(GHDL_SIM_WORK_DIR)'" | $(ghdl_sim_logger)
	@cp $(GHDL_WORK_DIR)/* $(GHDL_SIM_WORK_DIR)/
	@if [ -n "$(_TC_SIM_VHDL_FILES)" ]; then\
		echo "compiling testbench dependencies" | $(ghdl_sim_logger);\
	fi
	@for i in $(_TC_SIM_VHDL_FILES); do \
		echo "  compiling $$i" | $(ghdl_sim_logger);\
		$(GHDL_ANALYSE) --workdir=$(GHDL_SIM_WORK_DIR) $$i;\
	done;
	$(if $(strip $(_TC_SIM_PRE_CMD)), cd $(GHDL_SIM_WORK_DIR) && $(_TC_SIM_PRE_CMD) | $(ghdl_sim_logger))


ifeq ($(_TC_GUI),1)
_gsim_run: _gsim_setup
	@echo "Running GHDL simulation ('$(_TC_TB)') and dumping waveforms to '$(_TC_TB).dump.ghw'"
	cd $(GHDL_SIM_WORK_DIR) && $(GHDL_ELAB_RUN) $(GHDL_WAVE_OPT_ARG) --wave=$(_TC_TB).dump.ghw 2>&1 | $(_GHDL_SIM_FILTER) | $(ghdl_sim_logger); true
	gtkwave $(GHDL_SIM_WORK_DIR)/$(_TC_TB).dump.ghw $(_TC_GTK_WAVE_FILE)
else
_gsim_run: _gsim_setup
	@echo "Running GHDL simulation ('$(_TC_TB)')" | $(ghdl_sim_logger)
	cd $(GHDL_SIM_WORK_DIR); $(GHDL_ELAB_RUN) 2>&1 | $(_GHDL_SIM_FILTER) | $(ghdl_sim_logger); true
endif

#if we expect the testcase to fail, we remove all "report error" and "assertion error" lines from the log
_gsim_finish: _gsim_run
	$(if $(strip $(_TC_SIM_POST_CMD)), cd $(GHDL_SIM_WORK_DIR) && ( $(_TC_SIM_POST_CMD) ) | $(ghdl_sim_logger))
	@cat $(GHDL_SIM_LOG) | grep -E "report error|assertion error|report failure|assertion failure|ghdl:error|:error:|$(ERROR_PATTERN)" >> $(GHDL_SIM_ERRORS_LOG) || true
	@if [ $(_TC_EXPECT_FAILURE) -eq 1 ]; then\
		awk '/report error|assertion error/ {print > "$(GHDL_SIM_EXPECTED_ERRORS_LOG)"; next} {print}' $(GHDL_SIM_ERRORS_LOG) > $(GHDL_SIM_WORK_DIR)/temp.txt;\
		mv $(GHDL_SIM_WORK_DIR)/temp.txt $(GHDL_SIM_ERRORS_LOG); \
		if [ ! -s "$(strip $(GHDL_SIM_EXPECTED_ERRORS_LOG))" ]; then\
			echo "Expected an error to be reported during the testcase but got none." >> $(GHDL_SIM_ERRORS_LOG);\
		fi;\
	fi
	@cat $(GHDL_SIM_LOG) | grep -E "report warning|assertion warning" >> $(GHDL_SIM_WARNINGS_LOG) || true
	@$(call _print_tc_result,$(GHDL_SIM_ERRORS_LOG))

endif

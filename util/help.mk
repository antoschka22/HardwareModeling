ifndef HELP_MK
HELP_MK=1


.PHONY: help
help:
	@echo "Please refer to $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST))))/simple_flow.md"

endif

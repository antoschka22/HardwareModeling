#!/bin/bash

. "utils.sh"

# Run make, suppressing stdout but keeping stderr
if ! make -C "../" gcompile >/dev/null; then
	print_error "GHDL compilation failed!"
	exit 1
else
	print_ok "Code Compilation"
fi

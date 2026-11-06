#!/bin/bash

. "utils.sh"

# Get list of staged files
staged_files=$(git diff --cached --name-only)

# Get list of files modified in the working directory (compared to the staging area)
modified_files=$(git diff --name-only)

problem_found=0

# Check if any of the staged files are also in the list of modified files
for file in $staged_files; do
	if echo "$modified_files" | grep -q "^$file$"; then
		print_warning "File '$file' has been changed after being staged. Are you sure this is what you want?."
		problem_found=1
	fi
done

exit $problem_found


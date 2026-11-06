#!/usr/bin/sh

script_dir="$(dirname "$0")"

echo "Running git pre-commit hooks"
./check_staging_area.sh && ./check_code_compilation.sh && ./user_hooks.sh && ./check_commits_since_tag.sh


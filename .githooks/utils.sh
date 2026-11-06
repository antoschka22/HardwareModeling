#!/bin/bash

GREEN_COL="\033[0;32m"
RED_COL="\033[0;31m"
YELLOW_COL="\033[0;33m"
NO_COL="\033[0m"

BOLD="\e[1m"

function print_ok() {
	printf "[${GREEN_COL}OK$NO_COL] $1\n"
}

function print_warning() {
	printf "[${YELLOW_COL}WARNING$NO_COL] $1\n"
}

function print_error() {
	printf "[${RED_COL}ERROR$NO_COL] $1\n" 1>&2
}

function print_info() {
	printf "[INFO] $1\n"
}


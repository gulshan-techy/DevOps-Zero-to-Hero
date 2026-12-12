#!/bin/bash

# Command-line arguments are the values passed after the script name.
# Example:
# ./argument.sh Linux Scripting Cloud DevOps
# Here:
# $0 = script name
# $1 = Linux
# $2 = Scripting
# $3 = Cloud
# $4 = DevOps

echo "Script Name      : $0"
echo "First Argument   : $1"
echo "Second Argument  : $2"
echo "Third Argument   : $3"

echo "Total Arguments  : $#"
echo "All Arguments    : $@"

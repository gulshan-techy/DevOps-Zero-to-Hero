#!/bin/bash

read -p "Enter file or directory name: " name

if [ -f "$name" ]; then
    echo "File exists."

elif [ -d "$name" ]; then
    echo "Directory exists."

else
    echo "File or directory does not exist."
fi

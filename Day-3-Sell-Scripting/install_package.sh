#!/bin/bash

echo "Installing $1"

sudo yum install "$1" -y

echo "Successfully Installed $1"

sudo systemctl start "$1"
sudo systemctl enable "$1"

echo
echo "Service Status:"

sudo systemctl status "$1" --no-pager

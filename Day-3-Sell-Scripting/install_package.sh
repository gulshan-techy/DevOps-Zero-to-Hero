#!/bin/bash

echo "Installing $1"

sudo yum install $1 -y

echo "Successfully Installed $1"

systemctl status $1

systemctl start $1

systemctl enable $1

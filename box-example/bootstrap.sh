#!/bin/bash

# Control-node bootstrap for provisioning Windows boxes over WinRM
# (pywinrm provides the winrm ansible connection plugin).

sudo apt-get update && sudo apt-get install -y python3-pip
sudo pip3 install -U pip
sudo -H pip install ansible pywinrm

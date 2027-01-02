#!/bin/bash

# Provisions the box play (box.yml) against a remote Windows host over WinRM
# using plain ansible-playbook. Connection parameters come from the environment:
#   REMOTE_HOST       (required) address of the target Windows box
#   BOX_WINRM_USER    (optional, default Administrator)
#   BOX_WINRM_PASS    (required) WinRM password (no hardcoded credentials here)
#   BOX_NAME          (optional, defaults to the play name)

# Static parameters
WORKSPACE=$(
  cd "$(dirname "$0")"
  pwd
)

BOX_PLAYBOOK=$WORKSPACE/box.yml
BOX_ADDRESS=${REMOTE_HOST:?REMOTE_HOST is required}
BOX_USER=${BOX_WINRM_USER:-Administrator}
BOX_PWD=${BOX_WINRM_PASS:?BOX_WINRM_PASS is required}

set -euf -o pipefail
# Keep environment clean
export LC_ALL="C"

ansible-playbook -i "${BOX_ADDRESS}," -u "${BOX_USER}" \
  -e "ansible_password=${BOX_PWD}" "$BOX_PLAYBOOK"

#!/usr/bin/env bash
# Kernel-module packaging preflight. Does not install or replace host drivers.

set -euo pipefail

echo "kernel=$(uname -r)"
echo "arch=$(uname -m)"
echo "secure_boot=$(mokutil --sb-state 2>/dev/null || echo unavailable)"

missing=0
for cmd in gcc make; do
  if command -v "${cmd}" >/dev/null 2>&1; then
    echo "tool_${cmd}=present"
  else
    echo "tool_${cmd}=missing"
    missing=1
  fi
done

headers="/lib/modules/$(uname -r)/build"
if [[ -d "${headers}" ]]; then
  echo "kernel_headers=present"
  echo "kernel_headers_path=${headers}"
else
  echo "kernel_headers=missing"
  missing=1
fi

if command -v dkms >/dev/null 2>&1; then
  echo "dkms=present"
else
  echo "dkms=missing"
fi

if [[ -d /sys/firmware/efi ]]; then
  echo "firmware=uefi"
else
  echo "firmware=bios-or-unknown"
fi

if [[ "${missing}" -ne 0 ]]; then
  echo "preflight=FAILED"
  exit 1
fi
echo "preflight=PASSED"

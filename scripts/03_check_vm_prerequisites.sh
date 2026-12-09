#!/usr/bin/env bash
set -Eeuo pipefail

# Read-only preflight: does not create VM images, networks, or guests.
fail=0
command -v virsh >/dev/null 2>&1 || { echo '[FAIL] virsh is missing; install host prerequisites first.'; exit 1; }
if virsh -c qemu:///system version >/dev/null 2>&1; then echo '[ OK ] System libvirt connection responds.'
else echo '[WARN] System libvirt connection is unavailable.'; fail=1; fi
virsh -c qemu:///system net-list --all 2>/dev/null || { echo '[WARN] Could not inspect libvirt networks.'; fail=1; }
virsh -c qemu:///system pool-list --all 2>/dev/null || { echo '[WARN] Could not inspect libvirt storage pools.'; fail=1; }
command -v free >/dev/null 2>&1 && free -h || true
command -v df >/dev/null 2>&1 && df -h "$HOME" || true
printf '\nBefore VM creation, choose guest Ubuntu release, vCPU/RAM/disk limits, storage location, install media source/checksum, and networking mode.\n'
printf 'This check is read-only; it does not create a VM, alter networks, or allocate a disk.\n'
exit "$fail"

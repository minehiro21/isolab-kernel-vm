#!/usr/bin/env bash
set -Eeuo pipefail

# Read-only diagnostics for an Ubuntu KVM/QEMU host. This script makes no changes.
fail=0
ok() { printf '[ OK ] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; }
bad() { printf '[FAIL] %s\n' "$*"; fail=1; }

printf 'KNOD VM host check (read-only)\n\n'
if [[ -r /etc/os-release ]]; then
  . /etc/os-release
  printf 'OS: %s\n' "${PRETTY_NAME:-unknown}"
  [[ ${ID:-} == ubuntu ]] || warn "This guide targets Ubuntu; detected ${ID:-unknown}."
else
  warn "/etc/os-release is unavailable."
fi
printf 'Kernel: %s\n' "$(uname -r)"
printf 'Architecture: %s\n' "$(uname -m)"
if grep -Eqw 'vmx|svm' /proc/cpuinfo 2>/dev/null; then ok "CPU virtualization flag is exposed."
else bad "No vmx/svm flag found. Check firmware virtualization settings."; fi
if [[ -c /dev/kvm ]]; then
  ok "/dev/kvm exists."
  if [[ -r /dev/kvm && -w /dev/kvm ]]; then ok "Current user can access /dev/kvm."
  else warn "Current user cannot access /dev/kvm; inspect libvirt/session permissions."; fi
else warn "/dev/kvm is absent. KVM may not be installed, enabled, or exposed."; fi
if command -v lscpu >/dev/null 2>&1; then
  lscpu | awk -F: '/^(CPU\(s\)|Model name|Virtualization):/ {gsub(/^[ \t]+/, "", $2); print $1 ": " $2}'
fi
if command -v free >/dev/null 2>&1; then free -h; fi
if command -v df >/dev/null 2>&1; then df -h "$HOME"; fi
if command -v lspci >/dev/null 2>&1; then
  printf '\nDisplay/network devices (informational):\n'
  lspci | grep -Ei 'vga|3d|display|ethernet|network' || true
else warn "lspci unavailable; PCI inventory skipped."; fi
printf '\nNo packages, groups, services, disks, or firmware settings were changed.\n'
exit "$fail"

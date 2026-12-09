#!/usr/bin/env bash
set -Eeuo pipefail

# Default mode is preview only. Installation requires --apply and interactive consent.
apply=0
if [[ ${1:-} == "--apply" && $# == 1 ]]; then apply=1
elif [[ $# -ne 0 ]]; then printf 'Usage: %s [--apply]\n' "$0" >&2; exit 2; fi
[[ -r /etc/os-release ]] || { echo "Cannot identify host OS." >&2; exit 1; }
. /etc/os-release
[[ ${ID:-} == ubuntu ]] || { echo "Ubuntu host required; detected ${ID:-unknown}." >&2; exit 1; }
grep -Eqw 'vmx|svm' /proc/cpuinfo 2>/dev/null || { echo "No CPU virtualization flag is visible; check firmware first." >&2; exit 1; }
command -v sudo >/dev/null 2>&1 || { echo "sudo is required." >&2; exit 1; }

packages=(qemu-kvm libvirt-daemon-system libvirt-clients virtinst)
printf 'Host: %s\n' "${PRETTY_NAME:-Ubuntu}"
printf 'Planned packages: %s\n' "${packages[*]}"
printf 'Planned actions: refresh apt metadata, install packages, enable/start libvirt.\n'
printf 'No group membership, bridge, VM, disk image, or GPU passthrough will be configured.\n'
if (( ! apply )); then
  printf '\nPreview only. Review this script, then add --apply to request installation.\n'; exit 0
fi
[[ -t 0 ]] || { echo "--apply requires an interactive terminal." >&2; exit 2; }
printf '\nThis changes the host by installing packages and starting libvirt. Type INSTALL to continue: '
read -r confirmation
[[ $confirmation == INSTALL ]] || { echo "Cancelled; no changes made."; exit 0; }
sudo apt-get update
sudo apt-get install --no-install-recommends "${packages[@]}"
sudo systemctl enable --now libvirtd
printf '\nInstallation finished. No group membership was changed. Review libvirt access before VM creation.\n'

# isolab-kernel-vm

A documented development environment for learning Linux kernel development inside an Ubuntu VM while keeping an Ubuntu 26.04 host out of experiments.

## Scope and safety boundary

- Use KVM/QEMU on the host and perform kernel builds and experiments inside the guest.
- Do not use Docker for this setup.
- Host setup and guest setup are separate. The scripts here cover read-only host checks, an opt-in host package installation, and VM creation preflight only.
- No script installs a guest OS, creates a VM disk, or changes host firmware settings.
- A VM reduces the impact of guest crashes but is not an absolute security boundary. Keep host/guest sharing and device passthrough disabled unless separately reviewed.
- Vega iGPU passthrough is not assumed or configured.

## Repository layout

```text
scripts/
  01_check_host.sh
  02_install_kvm.sh
  03_check_vm_prerequisites.sh
```

## Host setup

Run the read-only check first:

```bash
bash scripts/01_check_host.sh
```

It reports OS/kernel/architecture, CPU virtualization flags, KVM device access, memory, free space, and visible PCI devices. It makes no changes. If virtualization flags are absent, inspect firmware settings yourself; the script does not change them.

Review the installer before use. Its default mode only prints planned actions:

```bash
bash scripts/02_install_kvm.sh
```

To install packages on an Ubuntu host, pass `--apply` and type `INSTALL` at its prompt:

```bash
bash scripts/02_install_kvm.sh --apply
```

This installs `qemu-kvm`, `libvirt-daemon-system`, `libvirt-clients`, and `virtinst`, refreshes apt metadata, and enables/starts libvirt. It does not change group membership, configure a bridge, create a VM, or set up GPU passthrough. Review package and service changes before confirming. Do not run this command unless you intend to change the host.

## VM creation preflight

After host setup, inspect libvirt and available host resources:

```bash
bash scripts/03_check_vm_prerequisites.sh
```

This check is read-only. Before creating a guest, decide the Ubuntu guest release, vCPU/RAM/disk limits, disk location, installation media and checksum, and networking mode. Prefer a disposable guest disk and take a powered-off baseline snapshot before kernel changes.

VM creation commands will be documented in a later step after those resource and networking choices are recorded. Keep the host installation and guest provisioning steps distinct.

## Guest setup

Install Ubuntu in the VM using the selected official installation media. Kernel headers, compilers, source trees, and all KNOD experiments belong inside the guest. Do not run guest instructions on the host. This repository does not yet provide a guest setup script.

## Recovery and limitations

A VM snapshot is a convenience, not a backup. Keep any important source changes in version control outside the disposable guest disk. This initial setup does not configure automatic snapshots, bridged networking, shared folders, PCI passthrough, or power measurement.

## References

- [Canonical Ubuntu Server documentation: libvirt](https://github.com/canonical/ubuntu-server-documentation/blob/main/docs/how-to/virtualisation/libvirt.md)
- [Canonical Ubuntu Server documentation: QEMU](https://github.com/canonical/ubuntu-server-documentation/blob/main/docs/how-to/virtualisation/qemu.md)
- [UIUC CS 423 kernel development environment guide](https://github.com/cs423-uiuc/cs423-uiuc.github.io/blob/master/fall26/mps/MP0.md) — course-specific guest workflow, not a host setup guide.

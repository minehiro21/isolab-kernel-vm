# isolab-kernel-vm

A small, documented development environment for learning Linux kernel development inside an Ubuntu VM, while keeping an Ubuntu 26.04 host out of the experiment.

## Scope

This repository documents environment setup and recovery. It does not contain kernel implementations or experimental kernel code.

- Run the lab in an Ubuntu guest managed by KVM/QEMU.
- Keep kernel builds, module experiments, and any Docker/Podman containers inside the guest VM.
- Use VM snapshots and tested rollback steps as recovery aids.
- Treat containers as guest-side dependency management: they share the guest kernel and are not a substitute for VM isolation.
- Do not run setup commands on the host unless a step is explicitly marked **Host** and its effects are explained.

## Design principles

The guest VM is the experiment boundary; the host remains the protected system. Virtualization reduces the chance that a guest kernel crash affects the host, but it is not an absolute security guarantee. Avoid unnecessary host/guest file sharing and device passthrough.

KVM/libvirt offers different VM execution modes with different trade-offs. We will document the chosen mode only after reviewing its privileges, AppArmor confinement, storage, and networking behavior for this use case.

## Setup status

This repository is a starting point. Host prerequisites, VM creation, snapshot/rollback, and guest tooling still need to be documented before any setup scripts are added.

## References

These upstream projects and guides are references; their setup commands are not copied or run automatically.

- [Canonical Ubuntu Server documentation: libvirt](https://github.com/canonical/ubuntu-server-documentation/blob/main/docs/how-to/virtualisation/libvirt.md) — KVM/libvirt setup, VM management, and system versus session mode trade-offs.
- [Canonical Ubuntu Server documentation: QEMU](https://github.com/canonical/ubuntu-server-documentation/blob/main/docs/how-to/virtualisation/qemu.md) — QEMU/KVM concepts and virtual disk basics.
- [UIUC CS 423 kernel development environment guide](https://github.com/cs423-uiuc/cs423-uiuc.github.io/blob/master/fall26/mps/MP0.md) — a course-specific kernel build and QEMU workflow; it assumes Ubuntu 24.04 and is not a direct host setup guide.
- [aweeraman/kernel-utils](https://github.com/aweeraman/kernel-utils) — small helpers for booting a built kernel with QEMU; relevant later, once the VM environment is ready for kernel testing.

## Licensing

This repository is licensed under the MIT License. See [LICENSE](LICENSE).

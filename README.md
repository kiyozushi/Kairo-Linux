# Kairo Linux

**Define your system.** Kairo Linux is an experimental Arch-based live desktop for x86_64. It pairs Niri with a Quickshell interface and a custom SDDM login screen.

[Download Alpha 3 and SHA256SUMS](https://github.com/kiyozushi/Kairo-Linux/releases/tag/v0.1.0-alpha.3) · [Release notes](ALPHA-3.md) · [Report an issue](https://github.com/kiyozushi/Kairo-Linux/issues)

![Aurora desktop with a green bar, Fish prompt, Fastfetch and notification centre](docs/screenshots/aurora.jpg)

## Try it in a virtual machine

Download the **public ISO** and **SHA256SUMS** from the release assets. Keep both in the same directory and run the following command there.

```sh
sha256sum -c SHA256SUMS
```

Continue only if the ISO reports `OK`. On a Linux host with QEMU, GTK and OpenGL support, start a test VM with 6 GiB of RAM, four virtual CPUs, no network and no attached hard disk.

```sh
qemu-system-x86_64 \
  -name "Kairo Linux Alpha 3" -machine q35,accel=kvm:tcg \
  -m 6144 -smp 4 -vga none \
  -device virtio-vga-gl,xres=1280,yres=720 \
  -display gtk,gl=on,grab-on-hover=on \
  -device virtio-rng-pci -device qemu-xhci -device usb-tablet \
  -boot d -cdrom kairo-linux-0.1.0-alpha.3-public-x86_64.iso \
  -nic none
```

| Public live session | Value |
| --- | --- |
| Username | `kairo` |
| Password | `kairo` |
| Hostname | `kairo-live` |
| Session | Niri |

No setup is required. You can leave the password and hostname as supplied. Everyone who downloads this ISO knows the password. Keep the VM isolated and avoid personal accounts or sensitive files. Changes in the live session disappear on reboot.

## Try the six palettes

![Sakura login screen with the palette selector at the bottom left and Niri selected](docs/screenshots/sakura.jpg)

1. Click the palette name at the bottom left to cycle through Midnight, Sakura, Aurora, Eclipse, Frost and Sunset.
2. Pick Aurora and sign in. The wallpaper, bar, terminal and notification centre should share its green accents.
3. Select Sakura in Quick Settings. Save your work and log out. The login screen should now show Sakura.

## Alpha 3 limitations

- Software graphics can leave the VM with a blank screen. The launch command above uses the accelerated configuration tested in QEMU.
- Quickshell may warn about a Qt version mismatch. If it crashes, include the warning and both package versions in your report.
- Synchronisation covers the six built-in palettes. This preview does not set up a permanent user account or hostname.

## Build from source

On an Arch build host with Archiso, Git, Bash, OpenSSL and the project dependencies installed, run these commands from the repository root.

| Goal | Command |
| --- | --- |
| Stage the public profile without building | `bash scripts/build-public.sh --check` |
| Build the public demo | `bash scripts/build-public.sh` |
| Build with a random test password | `bash scripts/build-login.sh` |

Builds write images to `out/` and staging files to `work/`. Keep test passwords and build logs private. When reporting a bug, include the ISO version, graphics settings, steps to reproduce and what appeared on screen.

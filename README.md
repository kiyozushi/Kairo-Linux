# Kairo Linux 0.1.0 Alpha 3 — Unified Theming

An experimental Arch-based x86_64 live ISO featuring Niri and Quickshell.

**Live login** — username `kairo`, password `kairo`. Choose Niri.
These credentials are public. Use an isolated VM for testing. Do not store secrets in this session.

- Choose Midnight, Sakura, Aurora, Eclipse, Frost or Sunset in the SDDM greeter.
- Change a built-in palette on the desktop and log out to see it on the greeter.
- Matching wallpaper, bar, Fish prompt, Fastfetch and notification centre.

Tested workflow: QEMU with VirtIO GPU acceleration and OpenGL. Software graphics may show a blank display. Quickshell may warn about a Qt version mismatch. Live changes are temporary. Custom desktop palette sync and installed-system persistence are outside this preview.

Verify the downloaded image with `sha256sum -c SHA256SUMS` in the download directory.
For an Arch build host with the project dependencies installed, run `bash scripts/build-public.sh` for the public demo or `bash scripts/build-login.sh` for a random test password. Keep build logs and generated passwords private.

#!/usr/bin/env bash
# Build a separate Kairo greeter test image without changing the original profile.
set -euo pipefail
cd "$(dirname "$0")/.."
case ${1:-} in ""|--check) ;; *) echo "Usage: $0 [--check]" >&2; exit 2;; esac
mkdir -p work out
run=$(mktemp -d "$PWD/work/login.XXXXXXXX")
p="$run/profile"
a="$p/airootfs"
e="$a/etc"
u="$e/systemd/system"
theme="$a/usr/share/sddm/themes/kairo"
cp -a profile "$p"
grep -qx sddm "$p/packages.x86_64" || printf 'sddm\n' >> "$p/packages.x86_64"
sed -i 's/^iso_version=.*/iso_version="0.1.0-alpha.3-login"/;s/^iso_label=.*/iso_label="KAIRO_A3"/' "$p/profiledef.sh"
bash -n "$p/profiledef.sh"
mkdir -p "$theme" "$e/sddm.conf.d"
# Kairo theme synchronisation
mkdir -p "$e/sysusers.d" "$e/tmpfiles.d"

install -m 644 assets/theme-sync/kairo-theme-users.conf \
    "$e/sysusers.d/kairo-theme.conf"

install -m 644 assets/theme-sync/kairo-theme.conf \
    "$e/tmpfiles.d/kairo-theme.conf"
cp -a assets/sddm/kairo/{KairoMark.qml,Main.qml,theme.conf,metadata.desktop,wallpapers} "$theme/"
sed -i 's/: userModel.lastUser$/: (userModel.lastUser || "kairo")/' "$theme/Main.qml"
cat > "$e/sddm.conf.d/10-kairo.conf" <<'CONF'
[General]
DisplayServer=x11
[Theme]
Current=kairo
[Users]
MinimumUid=1000
MaximumUid=60000
CONF
# SDDM owns the first VT. Niri reads its standard XDG config path.
rm "$u/getty@tty1.service.d/autologin.conf" "$e/skel/.config/fish/conf.d/kairo.fish"
rm -f "$u/multi-user.target.wants/sshd.service"
ln -s /usr/lib/systemd/system/sddm.service "$u/display-manager.service"
ln -s /usr/lib/systemd/system/graphical.target "$u/default.target"
ln -s ../.local/share/kairo-desktop/Kairo-Dotfiles/niri "$e/skel/.config/niri"
test -f "$e/skel/.config/niri/config.kdl"
test -x "$e/skel/.local/share/kairo-desktop/Kairo-Dotfiles/scripts/kairo-start"
for name in Midnight Sakura Eclipse Aurora Frost Sunset; do
    test -s "$theme/wallpapers/Kairo-$name-1920x1080.png"
done
# Local VM only. Never use a personal password or commit the generated password.
password=$(openssl rand -hex 5)
hash=$(printf '%s\n' "$password" | openssl passwd -6 -stdin)
sed -i "s|^kairo:[^:]*:|kairo:$hash:|;s|^root::|root:!:|" "$e/shadow"
grep -q '^kairo:\$6\$' "$e/shadow"
chmod 600 "$e/shadow"
echo "Login profile staged at $p"
if [[ ${1:-} == --check ]]; then exit 0; fi
printf '%s\n' "$password" > "$run/live-password"
echo "Keep this VM-only password file: $run/live-password"
sudo mkarchiso -v -r -w "$run/tmp" -o "$PWD/out" "$p" 2>&1 | tee "$run/build.log"
echo "Live VM login: kairo   Password: $password"
echo "ISO: $PWD/out/kairo-linux-0.1.0-alpha.3-login-x86_64.iso"

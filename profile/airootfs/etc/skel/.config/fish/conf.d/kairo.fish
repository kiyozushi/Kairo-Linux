# Kairo Linux — Automatic desktop startup

if status is-login; and status is-interactive
    if test "$USER" = kairo; and test (tty) = /dev/tty1; and not set -q WAYLAND_DISPLAY; and not set -q DISPLAY

        set -gx NIRI_CONFIG "$HOME/.local/share/kairo-desktop/Kairo-Dotfiles/niri/config.kdl"

        niri-session
    end
end
#!/usr/bin/env bash
set -e
export LC_ALL=C.UTF-8
cd "$(dirname "$(realpath "$0")")"

if [ "$EUID" -ne 0 ] || [ -z "$SUDO_USER" ] || [ "$SUDO_USER" = "root" ]; then
    echo "Run it from your user: sudo bash install.sh"
    exit 1
fi
if [ ! -f images/wallpaper.jpg ] || [ ! -f images/terminal.jpg ]; then
    echo "Missing images/wallpaper.jpg or images/terminal.jpg"
    exit 1
fi

clear
echo " - - - - - - Automatic setup - - - - - - "
printf "\n - Tools: git + GitHub CLI\n - Login screen: greetd + tuigreet\n - Terminal: Kitty + wallpaper + colors\n - RAM: zram-tools\n - Remove: LibreOffice + printing\n - Reboot at the end\n\n"

for ((i = 9; i > 0; i--)); do
    echo -ne "\rStarting in $i "
    sleep 1
done

clear
printf "# Update system\n"
apt update && apt upgrade -y
sleep 2

clear
printf "# Install git and GitHub CLI\n"
apt install -y git gh
sleep 1

clear
printf "# Setup zram\n"
apt install -y zram-tools
printf 'ALGO=zstd\nPERCENT=50\nPRIORITY=100\n' > /etc/default/zramswap
printf 'vm.swappiness=150\nvm.page-cluster=0\n' > /etc/sysctl.d/99-zram.conf
systemctl restart zramswap
sysctl --system
systemctl enable --now fstrim.timer
sleep 1

clear
printf "# Setup Kitty and wallpaper\n"
apt install -y kitty
sudo -u "$SUDO_USER" -H env DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$SUDO_UID/bus" bash -e <<'EOF'
mkdir -p ~/.config/kitty ~/.local/share/linux-configu
cp images/{wallpaper,terminal}.jpg ~/.local/share/linux-configu/
[ ! -f ~/.config/kitty/kitty.conf ] || cp ~/.config/kitty/kitty.conf ~/.config/kitty/kitty.conf.bak
printf 'background_image %s/.local/share/linux-configu/terminal.jpg\nbackground_image_layout cscaled\nbackground_tint 0.85\n' "$HOME" > ~/.config/kitty/kitty.conf
printf 'foreground #c0caf5\nbackground #1a1b26\ncursor #c0caf5\nselection_foreground #c0caf5\nselection_background #33467c\ncolor0 #15161e\ncolor1 #f7768e\ncolor2 #9ece6a\ncolor3 #e0af68\ncolor4 #7aa2f7\ncolor5 #bb9af7\ncolor6 #7dcfff\ncolor7 #a9b1d6\ncolor8 #414868\ncolor9 #f7768e\ncolor10 #9ece6a\ncolor11 #e0af68\ncolor12 #7aa2f7\ncolor13 #bb9af7\ncolor14 #7dcfff\ncolor15 #c0caf5\n' >> ~/.config/kitty/kitty.conf
for propiedad in $(xfconf-query -c xfce4-desktop -l | grep 'last-image$'); do
    xfconf-query -c xfce4-desktop -p "$propiedad" -s "$HOME/.local/share/linux-configu/wallpaper.jpg"
done
EOF
sleep 1

clear
printf "# Remove LibreOffice and printing\n"
apt purge -y 'libreoffice*' cups cups-daemon cups-client cups-browsed cups-filters system-config-printer
sleep 1

clear
printf "# Setup login screen\n"
apt install -y greetd tuigreet xinit
printf '[terminal]\nvt = 7\n\n[default_session]\ncommand = "tuigreet --time --remember --cmd startxfce4"\nuser = "_greetd"\n' > /etc/greetd/config.toml
install -d -o _greetd -g _greetd /var/cache/tuigreet
systemctl disable lightdm || true
systemctl enable -f greetd

clear
printf "# Clean system\n"
apt autoremove --purge -y
apt clean
sleep 1

printf "\nDone. After reboot run: gh auth login\n"
printf "Press Ctrl+C to cancel reboot\n"
for ((i = 10; i > 0; i--)); do
    echo -ne "\rRebooting in $i  "
    sleep 1
done
systemctl reboot
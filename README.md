# linux-configu

Automatic setup for Debian 13 with Xfce.

## What it does

- Updates the system
- Installs git and GitHub CLI
- Sets up zram (zstd, 50%) and swappiness
- Enables TRIM for SSD
- Installs Kitty with background image and colors
- Changes the desktop wallpaper
- Removes LibreOffice and printing (CUPS)
- Replaces LightDM with greetd + tuigreet
- Cleans unused packages and reboots

## Terminal

<img src="images/term-preview.png" alt="Terminal" width="300">

## Desktop

<img src="images/wallpaper.jpg" alt="Desktop" width="300">

## Usage

Run it from a terminal inside Xfce:

```bash
sudo apt install -y git
git clone https://github.com/baa4ts/linux-configu
cd linux-configu
sudo bash install.sh
```

After reboot, log in to GitHub:

```bash
gh auth login
```

## Warning

- It removes packages without asking and reboots at the end.
- Save your work before you run it.
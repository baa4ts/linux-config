# linux-configu

Automatic setup for Debian 13 with Xfce.

## What it does

- Updates the system
- Sets up zram (zstd, 50%) and swappiness
- Enables TRIM for SSD
- Installs Kitty with background image and Tokyo Night style colors
- Changes the desktop wallpaper
- Removes LibreOffice and printing (CUPS)
- Replaces LightDM with greetd + tuigreet
- Cleans unused packages and reboots

## Usage

Run it from a terminal inside Xfce:

```bash
sudo apt install -y git
git clone https://github.com/baa4ts/linux-config
cd linux-configu
sudo bash install.sh
```

## Files

```
linux-configu/
├── install.sh
└── images/
    ├── wallpaper.jpg
    └── terminal.jpg
```

## Warning

- It removes packages without asking and reboots at the end.
- Save your work before you run it.
- LightDM stays installed but disabled.
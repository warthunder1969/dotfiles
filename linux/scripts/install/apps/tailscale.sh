#!/bin/bash
#Warthunder's Simple Installation Script
#Version 1.5

# Ensure dialog is installed
if ! command -v dialog &> /dev/null; then
    echo "Error: 'dialog' is not installed. Please install it to use this script (e.g., sudo apt install dialog)."
    exit 1
fi

# Variables
app="Tailscale"
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
DESKTOP_FILE="$APP_DIR/tailscale.desktop"


# Define Menu and Summary
HEIGHT=15
WIDTH=40
CHOICE_HEIGHT=3
BACKTITLE="Warthunder's $app Installation Script"
TITLE="$app Installer"
MENU="Please choose an Installation Method:"

OPTIONS=(1 "Script (SH)")

CHOICE=$(dialog --clear \
                --backtitle "$BACKTITLE" \
                --title "$TITLE" \
                --menu "$MENU" \
                $HEIGHT $WIDTH $CHOICE_HEIGHT \
                "${OPTIONS[@]}" \
                2>&1 >/dev/tty)

clear
case $CHOICE in
   1)
        curl -fsSL https://tailscale.com/install.sh | sh
        sudo tailscale set --operator=$USER
        mkdir -p "$APP_DIR"

cat <<EOF > "$DESKTOP_FILE"
[Desktop Entry]
Type=Application
Version=1.0
Name=Tailscale
Comment=Secure Connectivity for AI, IoT & Multi-Cloud
Exec=tailscale systray
Icon=network-vpn
Terminal=true
Categories=System;Network;
StartupNotify=true
EOF

        chmod 0644 "$DESKTOP_FILE"


        #Refresh Desktop Database
       if command -v desktop-file-validate >/dev/null 2>&1; then
         desktop-file-validate "$DESKTOP_FILE"
       fi
       
       if command -v update-desktop-database >/dev/null 2>&1; then
         update-desktop-database "$APP_DIR"
       fi
       
       if dpkg-query -W -f='${Status}' "tailscale" 2>/dev/null | grep -q "ok installed"; then
            echo "$app was Installed"
       else
            echo "$app was NOT Installed"
        fi
        ;;

    *)
        echo "Script Aborted or Cancelled."
        ;;
esac

#!/bin/bash
# TUI Installer for Setting up my various Linux Systems.
# Version 0.7

# === System Functions === #
# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ============================================================================
# FUNCTIONS
# ============================================================================

intro() {
    clear
TITLE="Linux Setup Script"
DESCRIPTION="This is a Setup Script for Debian-based Distros to apply post-install tweaks for me (like Linux Mint.) Press YES to continue or NO to exit. "


# Display the welcome screen with Yes/No buttons
dialog --title "$TITLE" \
       --yesno "$DESCRIPTION" \
       12 50

# Capture the exit status
exit_status=$?

if [ $exit_status -eq 0 ]; then
    # User pressed Yes
    clear
    echo "Continuing with the script..."
else
    # User pressed No or ESC
    clear
    echo "Operation cancelled."
    exit 1
fi
clear

}




section_header() {
    echo -e "\n${BLUE}=== $1 ===${NC}\n"
}

get_os() {
    case "$OSTYPE" in
        linux*)
            if command -v apt > /dev/null 2>&1; then
                echo "apt is available"
            else
                echo "apt is not available"
                echo "apt is required"
                exit 0
            fi
            ;;
    esac
}

update_system() {
    # Apply System Updates
    sudo apt update && sudo apt upgrade -y
}


tweak_system() {
    section_header "Applying System Tweaks"

    echo "Optimizing swappiness"
        echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-custom.conf &>/dev/null

}


install_pkgs() {
    section_header "Installing APT Packages"
        sudo apt update
        sudo apt install -y git curl wget micro flameshot htop btop nvtop eza nala vlc fonts-noto-color-emoji libfreetype6 fontconfig libcairo2 nextcloud-desktop keepassxc dconf-editor virt-viewer
        sudo apt install -yy ttf-mscorefonts-installer

    section_header "Installing Flatpaks"
    flatpak install -y one.ablaze.floorp com.google.Chrome com.discordapp.Discord app.fluxer.Fluxer im.riot.Riot com.github.tchx84.Flatseal org.localsend.localsend_app md.obsidian.Obsidian dev.zed.Zed
}

configure_system() {
    echo "Configuring System"

    echo "Sensiblely Breaking Flatpak So it Works Correctly...."
        sudo flatpak override --device=dri
        sudo flatpak override --filesystem=home:ro
        sudo flatpak override --filesystem=$HOME/.local/share/applications:create
        sudo flatpak override --filesystem=$HOME/.local/share/icons:create

    # Check For Cinnamon
    if [[ "${XDG_CURRENT_DESKTOP,,}" == *"cinnamon"* ]] || [[ "${DESKTOP_SESSION,,}" == *"cinnamon"* ]]; then
        echo "Applying Cinnamon Specific Settings"
        # Themes
        gsettings set org.cinnamon.desktop.interface icon-theme "Mint-Y"
        gsettings set org.cinnamon.desktop.interface gtk-theme "Mint-Y-Dark"
        gsettings set org.cinnamon.theme name "Mint-Y-Dark"
        gsettings set org.cinnamon.desktop.interface font-name "Noto Sans Regular 10"
	    gsettings set org.nemo.desktop font "Noto Sans Regular 12"
	    gsettings set org.cinnamon.desktop.wm.preferences titlebar-font "Noto Sans Bold 10"

		# Define Special Paths
		CUST_SCHEMA="org.cinnamon.desktop.keybindings.custom-keybinding"
		CUST_PATH="/org/cinnamon/desktop/keybindings/custom-keybindings/custom0/"
		WM="org.cinnamon.desktop.keybindings.wm"

		# Custom Keybinds
		gsettings set org.cinnamon.desktop.keybindings looking-glass-keybinding "[]"
		gsettings set org.cinnamon.desktop.keybindings show-desklets "['<Shift><Super>d']"
		gsettings set org.cinnamon.desktop.keybindings custom-list "['custom0']"
		gsettings set "${CUST_SCHEMA}:${CUST_PATH}" name "Flameshot"
		gsettings set "${CUST_SCHEMA}:${CUST_PATH}" command "flameshot gui"
		gsettings set "${CUST_SCHEMA}:${CUST_PATH}" binding "['<Primary>Control_R']"

        # Media Keys
        gsettings set org.cinnamon.desktop.keybindings.media-keys calculator "['<Super>c']"
        gsettings set org.cinnamon.desktop.keybindings.media-keys email "['<Super>m']"
        gsettings set org.cinnamon.desktop.keybindings.media-keys help "['<Super>h']"
        gsettings set org.cinnamon.desktop.keybindings.media-keys screensaver "['<Super>l', 'XF86ScreenSaver']"
        gsettings set org.cinnamon.desktop.keybindings.media-keys screenshot-clip "[Print]"
        gsettings set org.cinnamon.desktop.keybindings.media-keys search "['<Super>s']"
        gsettings set org.cinnamon.desktop.keybindings.media-keys terminal "['<Super>Return']"
        gsettings set org.cinnamon.desktop.keybindings.media-keys www "['<Super>b']"

        # Window and Workspace Management
        gsettings set $WM switch-to-workspace-1 "['<Super>1']"
        gsettings set $WM switch-to-workspace-2 "['<Super>2']"
		gsettings set $WM switch-to-workspace-3 "['<Super>3']"
		gsettings set $WM switch-to-workspace-4 "['<Super>4']"
        gsettings set $WM move-to-workspace-1 "['<Super><Shift>1']"
        gsettings set $WM move-to-workspace-2 "['<Super><Shift>2']"
        gsettings set $WM move-to-workspace-3 "['<Super><Shift>3']"
        gsettings set $WM move-to-workspace-4 "['<Super><Shift>4']"
		gsettings set $WM switch-to-workspace-down "['<Super>KP_Down']"
		gsettings set $WM switch-to-workspace-left "['<Super>KP_Left']"
		gsettings set $WM switch-to-workspace-right "['<Super>KP_Right']"
		gsettings set $WM switch-to-workspace-up "['<Super>KP_Up']"
        gsettings set $WM activate-window-menu "[]"
        gsettings set $WM move-to-center "['<Super><Shift>KP_Begin']"
        gsettings set $WM move-to-corner-ne "['<Super><Shift>KP_Page_Up']"
        gsettings set $WM move-to-corner-nw "['<Super><Shift>KP_Home']"
        gsettings set $WM move-to-corner-se "['<Super><Shift>KP_Next']"
        gsettings set $WM move-to-corner-sw "['<Super><Shift>KP_End']"
        gsettings set $WM move-to-side-n "['<Super><Shift>KP_Up']"
        gsettings set $WM move-to-side-s "['<Super><Shift>KP_Down']"
        gsettings set $WM move-to-side-w "['<Super><Shift>KP_Insert']"
        gsettings set $WM move-to-side-e "['<Super><Shift>KP_Right']"
		gsettings set org.cinnamon.desktop.keybindings.wm maximize "['<Super><Shift>Up']"
		gsettings set org.cinnamon.desktop.keybindings.wm minimize "['<Super><Shift>Down']"
		gsettings set org.cinnamon.desktop.keybindings.wm close "['<Super><Shift>X']"
    else
        echo "Not running Cinnamon, moving on..."
        exit 0
    fi
    if [[ "${XDG_CURRENT_DESKTOP,,}" == *"xfce"* ]] || [[ "${DESKTOP_SESSION,,}" == *"xfce"* ]]; then
        echo "Applying XFCE Specific Settings..."
        # Themes
        xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "Mint-Y"
        xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "Mint-Y-Dark"
        xfconf-query -c xfwm4 -p /general/theme -n -t string -s "Mint-Y-Dark"
        xfconf-query -c xsettings -p /Gtk/FontName -n -t string -s "Noto Sans Regular 10"
        xfconf-query -c xfwm4 -p /general/title_font -n -t string -s "Noto Sans Bold 10"
        xfconf-query -c xfce4-desktop -p /desktop-icons/use-custom-font-size -n -t bool -s true
        xfconf-query -c xfce4-desktop -p /desktop-icons/font-size -n -t double -s 12

        # Define Special Paths
        KB="xfce4-keyboard-shortcuts"

        # Custom Keybinds
        xfconf-query -c $KB -p "/commands/custom/<Primary>Control_R" -n -t string -s "flameshot gui"

        # Media Keys
        xfconf-query -c $KB -p "/commands/custom/<Super>c" -n -t string -s "mate-calc"
        xfconf-query -c $KB -p "/commands/custom/<Super>m" -n -t string -s "exo-open --launch MailReader"
        xfconf-query -c $KB -p "/commands/custom/<Super>h" -n -t string -s "yelp"
        xfconf-query -c $KB -p "/commands/custom/<Super>l" -n -t string -s "xflock4"
        xfconf-query -c $KB -p "/commands/custom/XF86ScreenSaver" -n -t string -s "xflock4"
        xfconf-query -c $KB -p "/commands/custom/Print" -n -t string -s "xfce4-screenshooter -c -f"
        xfconf-query -c $KB -p "/commands/custom/<Super>s" -n -t string -s "xfce4-appfinder"
        xfconf-query -c $KB -p "/commands/custom/<Super>Return" -n -t string -s "exo-open --launch TerminalEmulator"
        xfconf-query -c $KB -p "/commands/custom/<Super>b" -n -t string -s "exo-open --launch WebBrowser"

        # Window and Workspace Management
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>1" -n -t string -s "workspace_1_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>2" -n -t string -s "workspace_2_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>3" -n -t string -s "workspace_3_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>4" -n -t string -s "workspace_4_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>KP_Down" -n -t string -s "down_workspace_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>KP_Left" -n -t string -s "left_workspace_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>KP_Right" -n -t string -s "right_workspace_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super>KP_Up" -n -t string -s "up_workspace_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Page_Up" -n -t string -s "tile_up_right_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Home" -n -t string -s "tile_up_left_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Next" -n -t string -s "tile_down_right_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_End" -n -t string -s "tile_down_left_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Up" -n -t string -s "tile_up_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Down" -n -t string -s "tile_down_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Insert" -n -t string -s "tile_left_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>KP_Right" -n -t string -s "tile_right_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>Up" -n -t string -s "maximize_window_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>Down" -n -t string -s "hide_window_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Super><Shift>X" -n -t string -s "close_window_key"
        xfconf-query -c $KB -p "/xfwm4/custom/<Alt>space" -r 2>/dev/null || true

    else
        echo "Not running XFCE, moving on ..."
        exit 0
    fi



}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    # Count total steps (update this number based on what you're running)
    TOTAL_STEPS=16

    echo -e "${BLUE}╔════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  System Setup & Installation Tool  ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════╝${NC}"

    # Run modules in order
    get_os
    intro
    update_system
    tweak_system
    install_pkgs
    configure_system

    # Summary
    echo -e "\n${BLUE}=== Setup Complete ===${NC}"
    echo -e "${GREEN}All tasks have been completed!${NC}\n"
}

# Run main function
main

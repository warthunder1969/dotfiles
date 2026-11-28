#!/bin/bash
#Warthunder's Virtualbox installation script
#Version 1.0

# Ensure dialog is installed
if ! command -v dialog &> /dev/null; then
    echo "Error: 'dialog' is not installed. Please install it to use this script (e.g., sudo apt install dialog)."
    exit 1
fi



# Variables
VM=$HOME/VMs/
ISO=$HOME/VMs/ISOs/
app="Virtualbox"
readonly KEY_URL="https://www.virtualbox.org/download/oracle_vbox_2016.asc"
readonly REPO_URL="https://download.virtualbox.org/virtualbox/debian"
readonly KEYRING="/usr/share/keyrings/oracle-virtualbox-2016.gpg"
readonly LIST_FILE="/etc/apt/sources.list.d/virtualbox.list"
TARGET_USER=""
CODENAME=""
DISTRO_NAME=""

# Functions
log()  { printf '\n\e[1;34m==>\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33mWARNING:\e[0m %s\n' "$*" >&2; }
die()  { printf '\e[1;31mERROR:\e[0m %s\n' "$*" >&2; exit 1; }

trap 'die "Script failed at line $LINENO. Check the output above for details."' ERR

check_root() {
    [[ $EUID -eq 0 ]] || die "Please run this script with sudo."
    TARGET_USER="${SUDO_USER:-}"
    [[ -n "$TARGET_USER" && "$TARGET_USER" != "root" ]] \
        || die "Run this with sudo from your normal user account so the script knows whom to add to the vboxusers group."
}

detect_distro() {
    [[ -r /etc/os-release ]] || die "/etc/os-release not found; cannot detect the distro."
    # shellcheck disable=SC1091
    . /etc/os-release

    local family=""
    case "${ID:-}" in
        ubuntu|debian|linuxmint|pop|elementary|zorin|neon) family="debian" ;;
    esac
    if [[ -z "$family" ]]; then
        case " ${ID_LIKE:-} " in
            *" debian "*|*" ubuntu "*) family="debian" ;;
        esac
    fi
    [[ -n "$family" ]] || die "Unsupported distro '${PRETTY_NAME:-unknown}'. This script supports Ubuntu/Debian-based systems only."

    # Mint and other Ubuntu derivatives expose the Ubuntu base codename here;
    # plain Debian only sets VERSION_CODENAME.
    CODENAME="${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}"
    [[ -n "$CODENAME" ]] || die "Could not determine the release codename."
    DISTRO_NAME="${PRETTY_NAME:-$ID}"

    log "Detected: $DISTRO_NAME (repository codename: $CODENAME)"
}

check_architecture() {
    local arch
    arch="$(dpkg --print-architecture)"
    [[ "$arch" == "amd64" ]] || die "Oracle's repository only provides amd64 packages (this system is $arch)."
}

install_prerequisites() {
    log "Installing prerequisites (curl, gnupg, ca-certificates)"
    apt-get update -qq
    apt-get install -y -qq ca-certificates curl gnupg
}

check_secure_boot() {
    if command -v mokutil >/dev/null 2>&1 && mokutil --sb-state 2>/dev/null | grep -qi "enabled"; then
        warn "Secure Boot is enabled. VirtualBox's kernel modules must be signed. The installer may ask you to create a MOK password; after installing, reboot and complete the blue MOK Manager screen, or the modules will not load."
    fi
}

add_repository() {
    log "Checking that Oracle provides VirtualBox packages for '$CODENAME'"
    if ! curl -fsSI "$REPO_URL/dists/$CODENAME/Release" >/dev/null 2>&1; then
        die "Oracle's repository has no '$CODENAME' release. Your distro may be too new or too old for the repository."
    fi

    log "Importing Oracle's signing key"
    local tmp
    tmp="$(mktemp)"
    curl -fsSL "$KEY_URL" -o "$tmp"
    gpg --batch --yes --dearmor -o "$KEYRING" "$tmp"
    rm -f "$tmp"
    chmod 644 "$KEYRING"

    log "Writing repository entry to $LIST_FILE"
    echo "deb [arch=amd64 signed-by=$KEYRING] $REPO_URL $CODENAME contrib" > "$LIST_FILE"
}

find_latest_package() {
    apt-get update -qq
    apt-cache search --names-only '^virtualbox-[0-9]+\.[0-9]+$' \
        | awk '{print $1}' \
        | sort -V \
        | tail -n 1
}

install_virtualbox() {
    local pkg
    pkg="$(find_latest_package)"
    [[ -n "$pkg" ]] || die "Could not find any VirtualBox package in the repository."
    log "Latest VirtualBox package found: $pkg"

    log "Installing kernel headers (needed to build VirtualBox kernel modules)"
    apt-get install -y -qq "linux-headers-$(uname -r)" \
        || apt-get install -y -qq linux-headers-generic

    log "Installing $pkg"
    apt-get install -y "$pkg"
}

configure_groups() {
    log "Adding '$TARGET_USER' to the vboxusers group"
    getent group vboxusers >/dev/null || groupadd --system vboxusers
    usermod -aG vboxusers "$TARGET_USER"
}

verify() {
    log "Verifying the installation"
    if command -v vboxmanage >/dev/null 2>&1; then
        echo "VirtualBox version: $(vboxmanage --version)"
    else
        die "vboxmanage was not found after installation."
    fi

    if lsmod | grep -q "^vboxdrv"; then
        echo "Kernel module vboxdrv is loaded."
    else
        warn "The vboxdrv module is not loaded yet. Try 'sudo /sbin/vboxconfig' and then reboot. With Secure Boot enabled, complete the MOK enrollment first."
    fi
}

# Define the Title and the Summary Message
DIALOG_TITLE="WELCOME"

# Use triple quotes for cleaner multi-line strings in the message
SCRIPT_SUMMARY="
Welcome to Warthunder's $app Install Script!

This script is for doing the following actions:

1. Install $app.
2. Put your user in the proper groups.
3. Set and restart the correct systemd services.

This script is provided as-is. Press OK to Continue.
"
dialog --clear \
    --title "$DIALOG_TITLE" \
    --msgbox "$SCRIPT_SUMMARY" 15 60 \
    2>&1 >/dev/tty

# Clear the dialog screen upon exit
clear
main() {
    check_root
    detect_distro
    check_architecture
    install_prerequisites
    check_secure_boot
    add_repository
    install_virtualbox
    configure_groups
    verify

    log "Done. Log out and back in (or reboot) so your new vboxusers group membership takes effect."
    echo "The VirtualBox Extension Pack is not installed. Download it from virtualbox.org if you need USB 2.0/3.0 or RDP support."
}

main "$@"


# to display the box correctly and capture the exit status.
dialog --title "Confirmation" --yesno "Do you want to Setup Directories? Location: /home/$USER/VMs  /home/$USER/VMs/ISOs"  10 30 2>/dev/tty

# Capture the exit code of the dialog command
response=$?

case $response in
    0)
        echo "User selected Yes. Proceeding..."
        mkdir -p $VM 
        ;;
    1)
        echo "No. Directories Created."
        exit 1
        ;;
    255)
        echo "Dialog box closed (e.g., by Escape key). Exiting..."
        exit 1
        ;;
esac
clear




#!/bin/bash

# Disable screen blanking via raspi-config (1 = disable, 0 = enable)
sudo raspi-config nonint do_blanking 1

# Also apply X11 fallbacks if running an X server
if [ -n "$DISPLAY" ] && command -v xset >/dev/null 2>&1; then
    xset s off         # Disable screensaver
    xset -dpms         # Disable Display Power Management Signaling (Energy Star)
    xset s noblank     # Prevent video output from blanking
fi

echo "Screen blanking and screensaver disabled."

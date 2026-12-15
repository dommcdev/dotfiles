#!/usr/bin/env bash

pause_and_continue() {
    echo ""
    read -rp "Press enter to continue... "
}

sign_in_google() {
    read -rp "Would you like to sign in to your Google account? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        xdg-open https://accounts.google.com
        pause_and_continue
    fi
}

login_sites() {
    read -rp "Please sign in to ProtonPass, GitHub, and Claude. Done? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        pause_and_continue
    fi
}

login_claude() {
    read -rp "Would you like to authenticate claude code? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        claude auth login
        pause_and_continue
    fi
}

login_opencode() {
    read -rp "Would you like to authenticate opencode? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        opencode auth login
        pause_and_continue
    fi
}

connect_browse() {
    read -rp "Would you like to connect OpenCode browse to Chrome? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        ~/.local/bin/browse install --agent opencode
        pause_and_continue
    fi
}

auth_github() {
    read -rp "Would you like to authenticate git and clone repos? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        gh auth login --web -p https
        bash ~/dev/dotfiles/scripts/install/clone-gitrepos.sh
        pause_and_continue
    fi
}

enroll_fingerprints() {
    read -rp "Would you like to enroll fingerprints? [Y/n] "
    if [[ "${REPLY,,}" =~ ^y$|^$ ]]; then
        bash ~/.local/bin/enroll-fingerprints.sh
        pause_and_continue
    fi
}


sign_in_google
login_sites
login_claude
login_opencode
#TODO login agy
connect_browse
auth_github
enroll_fingerprints
# Syncthing
# Set up chrome stuff - don't show cards/shortcuts, set wallpaper
# Copy dotfiles env file
# Setup google calender in noctalia, sync greeter
# OpenCode remote envs
# If on a new monitor, noctalia widgets/stuff will need to be redone
# Wrangler

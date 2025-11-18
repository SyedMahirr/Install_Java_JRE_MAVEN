#!/bin/bash

# ===========================================
# macOS DEV ENV SETUP SCRIPT
# Installs Java JDK, Maven, IntelliJ IDEA, Git, Notepad++ using Homebrew.
# Prevents sleep until user closes Terminal.
# Author: Syed Alam (Final Version)
# ===========================================

LOGFILE="$HOME/dev-env-setup.log"
SUMMARY=()

# ===========================
# FUNCTIONS
# ===========================
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOGFILE"
}

update_zshrc() {
    local line="$1"
    if ! grep -Fxq "$line" "$HOME/.zshrc"; then
        echo "$line" >> "$HOME/.zshrc"
        log "Added '$line' to ~/.zshrc"
    fi
}

install_tool() {
    local tool="$1"
    local brew_name="$2"
    local cask="$3"

    read -p "Do you want to install $tool? (Y/N): " choice
    if [[ "$choice" == "Y" || "$choice" == "y" ]]; then
        if [[ "$cask" == "true" ]]; then
            brew install --cask "$brew_name"
        else
            brew install "$brew_name"
        fi
        if [[ $? -eq 0 ]]; then
            log "$tool installed successfully."
            SUMMARY+=("$tool: Installed ✅")
            echo "$tool installation completed successfully."
        else
            log "$tool installation failed."
            SUMMARY+=("$tool: Failed ❌")
            echo "$tool installation failed."
        fi
    else
        SUMMARY+=("$tool: Skipped")
    fi
}

# ===========================
# PREVENT SLEEP
# ===========================
echo "Preventing system sleep until you close this terminal..."
caffeinate -dimsu &  # Runs in background to keep system awake

# ===========================
# CHECK HOMEBREW
# ===========================
if ! command -v brew &>/dev/null; then
    echo "Homebrew not found. Installing..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# ===========================
# DIRECTORY CHECK
# ===========================
DEFAULT_DIR="$HOME/DevTools"
read -p "Do you already have a DevTools directory in your home folder? (Y/N): " hasDevTools

if [[ "$hasDevTools" == "Y" || "$hasDevTools" == "y" ]]; then
    echo "Using existing DevTools directory."
elif [[ "$hasDevTools" == "N" || "$hasDevTools" == "n" ]]; then
    read -p "Do you want to create a DevTools directory in your home folder? (Y/N): " createChoice
    if [[ "$createChoice" == "Y" || "$createChoice" == "y" ]]; then
        mkdir -p "$DEFAULT_DIR"
        echo "Directory '$DEFAULT_DIR' created successfully."
        log "Created directory: $DEFAULT_DIR"
    else
        echo "Proceeding without creating DevTools directory."
    fi
fi

read -p "Enter installation directory (default: $DEFAULT_DIR): " INSTALL_DIR
if [[ -z "$INSTALL_DIR" ]]; then
    INSTALL_DIR="$DEFAULT_DIR"
fi
mkdir -p "$INSTALL_DIR"

# ===========================
# MAIN INSTALLATION FLOW
# ===========================
echo "Starting installation process..."
log "Script started."

install_tool "Java JDK" "openjdk" "false"
install_tool "Maven" "maven" "false"
install_tool "Git" "git" "false"
install_tool "IntelliJ IDEA" "intellij-idea" "true"
install_tool "Notepad++" "notepad-plus-plus" "true"

# ===========================
# UPDATE ENVIRONMENT VARIABLES
# ===========================
JAVA_HOME=$(/usr/libexec/java_home)
update_zshrc "export JAVA_HOME=$JAVA_HOME"
update_zshrc "export PATH=\$PATH:\$JAVA_HOME/bin"
update_zshrc "export PATH=\$PATH:/usr/local/bin"

log "Environment variables updated in ~/.zshrc"
SUMMARY+=("Environment: Updated")

# ===========================
# SUMMARY
# ===========================
echo -e "\n===== INSTALLATION SUMMARY ====="
for item in "${SUMMARY[@]}"; do
    echo "$item"
done
log "Installation completed."
echo -e "\n✅ All selected tools installed successfully. Restart your terminal or run 'source ~/.zshrc' to apply changes."
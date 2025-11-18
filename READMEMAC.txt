

# ===========================================

# macOS Development Environment Setup Guide

# Installs: Java JDK, Maven, IntelliJ IDEA, Git, Notepad++

# Author: Syed Alam

# ===========================================

## 1. Prerequisites

*   macOS 12 or later
*   Terminal (default shell: zsh)
*   **Homebrew** installed  
    If not installed, the script will install it automatically.
*   Internet connection

***

## 2. Download the Script

1.  Copy the full macOS script provided.
2.  Open a text editor (VS Code, Sublime, or TextEdit in plain text mode).
3.  Paste the script.
4.  Save as:
        setup-dev-env-mac.sh
    (Encoding: UTF-8)

***

## 3. Make It Executable

Open Terminal and run:

```bash
chmod +x setup-dev-env-mac.sh
```

***

## 4. Run the Script

Navigate to the script location:

```bash
cd /path/to/script
```

Run:

```bash
./setup-dev-env-mac.sh
```

***

## 5. Installation Steps

*   The script will prompt:
        Type 'install' to set up tools or 'uninstall' to remove them
    → Type `install`

*   Then you’ll be asked for each component:
        Do you want to install Java JDK? (Y/N)
        Do you want to install Maven? (Y/N)
        Do you want to install Git? (Y/N)
        Do you want to install IntelliJ IDEA? (Y/N)
        Do you want to install Notepad++? (Y/N)

Answer `Y` or `N` for each.

***

## 6. What Happens

*   Installs selected tools using **Homebrew**.
*   Updates environment variables in `~/.zshrc`:
    *   `JAVA_HOME`
    *   Adds `JAVA_HOME/bin` and `/usr/local/bin` to PATH.
*   Logs all actions to:
        ~/dev-env-setup.log
*   Displays a summary like:
        Java JDK : Installed
        Maven : Installed
        Git : Installed
        IntelliJ IDEA : Installed
        Notepad++ : Installed
        Environment : Updated

***

## 7. Apply Changes

After installation, run:

```bash
source ~/.zshrc
```

or restart your terminal.

***

## 8. Verify Installation

Run:

```bash
java -version
mvn -version
git --version
```

For IntelliJ IDEA and Notepad++, check your Applications folder.

***

## 9. Uninstall

Run the script again and type:

    uninstall

Then answer `Y/N` for each tool you want to remove.

***

## 10. Log File

Check:

    ~/dev-env-setup.log

for detailed actions and errors.

***

## Optional: Install Homebrew Manually

If the script fails to install Homebrew automatically, you can install it manually:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Then add Homebrew to your PATH:

```bash
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
source ~/.zshrc
```

***

## Notes:

*   This script uses official Homebrew formulas and casks.
*   IntelliJ IDEA and Notepad++ are installed via Homebrew Cask.
*   If you encounter permission issues, ensure you run the script with proper user privileges.
*   For production environments, consider adding SHA256 checksum validation for downloads.

***


# ===========================================
# Windows Development Environment Setup Guide
# Installs: Java JDK, Java JRE, Maven, IntelliJ IDEA, Git
# Author: Syed Alam
# ===========================================

## 1. Prerequisites
- Windows 10 or later
- PowerShell 5.1 or newer
- Administrator privileges
- Internet connection

---

## 2. Download the Script
1. Copy the full script provided.
2. Open Notepad or VS Code.
3. Paste the script.
4. Save as:
   setup-dev-env.ps1
   (Encoding: UTF-8 without BOM)

---

## 3. Run the Script
### Option A: Quick Run (Temporary Policy Change)
Open PowerShell as Administrator and run:
powershell -ExecutionPolicy Bypass -File "C:\Users\alams\Documents\Installation_Program\Installation_Program\setup-dev-env.ps1"

### Option B: Safer Method
1. Unblock the script:
   Unblock-File -Path "C:\path\setup-dev-env.ps1"
2. Run:
   powershell -File "C:\path\setup-dev-env.ps1"

### Option C: Direct Execution
cd "C:\path"
.\setup-dev-env.ps1

---

## 4. Installation Steps
- The script will prompt:
  Enter installation directory (default: C:\DevTools)
  → Press Enter for default or type a custom path (e.g., D:\DevTools)

- Then:
  Type 'install' to set up tools or 'uninstall' to remove them
  → Type install

- You’ll be asked for each component:
  Do you want to install Java JDK? (Y/N)
  Do you want to install Java JRE? (Y/N)
  Do you want to install Maven? (Y/N)
  Do you want to install IntelliJ IDEA? (Y/N)
  Do you want to install Git? (Y/N)

Answer Y or N for each.

---

## 5. What Happens
- Downloads each tool with retry logic.
- Installs JDK, JRE, Maven, Git silently.
- IntelliJ IDEA installer is downloaded (manual install required).
- Updates environment variables (JAVA_HOME, JRE_HOME, MAVEN_HOME, PATH).
- Performs version checks in a new PowerShell session.
- Displays a summary like:
  Java JDK : Installed (openjdk version "17.0.12")
  Java JRE : Installed (openjdk version "17.0.12")
  Maven : Installed (Apache Maven 3.9.9)
  Git : Installed (git version 2.51.2)
  IntelliJ IDEA : Downloaded (Manual install required)

---

## 6. Verify Installation
Open a new PowerShell window and run:
java -version
mvn -version
git --version

For IntelliJ IDEA, run the downloaded .exe manually.

---

## 7. Uninstall
Run the script again and type:
uninstall
This removes installed files and clears environment variables.

---

## 8. Log File
Check:
setup-dev-env.log
for detailed actions and errors.

---

## Notes:
- This script uses official URLs for all tools.
- IntelliJ IDEA requires manual installation after download.
- If you encounter permission issues, ensure you run PowerShell as Administrator.

---

## Optional Security:
For production environments, enable SHA256 checksum validation for all downloads.



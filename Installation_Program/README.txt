# ===========================================
# Windows Development Environment Setup Guide
# Installs: Java JDK, Java JRE, Maven, IntelliJ IDEA, Git, Notepad++
# Author: Syed Alam
# ===========================================

# -------------------------------
# 1. Prompt for Install Directory
# -------------------------------
$InstallDir = Read-Host "Enter installation directory (default: C:\DevTools)"
if ([string]::IsNullOrWhiteSpace($InstallDir)) {
    $InstallDir = "C:\DevTools"
}
if (!(Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir | Out-Null
}

# -------------------------------
# 2. Prompt for Action
# -------------------------------
$action = Read-Host "Type 'install' to set up tools or 'uninstall' to remove them"

# -------------------------------
# 3. Functions
# -------------------------------

function Install-JDK {
    param([string]$InstallDir)
    $url = "https://download.oracle.com/java/17/latest/jdk-17_windows-x64_bin.exe"
    $installer = "$InstallDir\jdk-installer.exe"
    Write-Host "Downloading Java JDK..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing -ErrorAction Stop
        Start-Process -FilePath $installer -ArgumentList "/s" -Wait -ErrorAction Stop
        Write-Host "✅ Java JDK installed successfully."
        Add-Content "$InstallDir\setup-dev-env.log" "Java JDK : Installed ($(Get-Date))"
    } catch {
        Write-Host "❌ Failed to install Java JDK: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "Java JDK : Failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

function Install-JRE {
    param([string]$InstallDir)
    $url = "https://download.oracle.com/java/17/latest/jre-17_windows-x64_bin.exe"
    $installer = "$InstallDir\jre-installer.exe"
    Write-Host "Downloading Java JRE..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing -ErrorAction Stop
        Start-Process -FilePath $installer -ArgumentList "/s" -Wait -ErrorAction Stop
        Write-Host "✅ Java JRE installed successfully."
        Add-Content "$InstallDir\setup-dev-env.log" "Java JRE : Installed ($(Get-Date))"
    } catch {
        Write-Host "❌ Failed to install Java JRE: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "Java JRE : Failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

function Install-Maven {
    param([string]$InstallDir)
    $url = "https://dlcdn.apache.org/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip"
    $zip = "$InstallDir\maven.zip"
    Write-Host "Downloading Maven..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -ErrorAction Stop
        Expand-Archive -Path $zip -DestinationPath $InstallDir -Force
        Write-Host "✅ Maven installed successfully."
        Add-Content "$InstallDir\setup-dev-env.log" "Maven : Installed ($(Get-Date))"
    } catch {
        Write-Host "❌ Failed to install Maven: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "Maven : Failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

function Install-IntelliJ {
    param([string]$InstallDir)
    $url = "https://download.jetbrains.com/idea/ideaIC-2024.2.2.exe"
    $installer = "$InstallDir\intellij-installer.exe"
    Write-Host "Downloading IntelliJ IDEA..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing -ErrorAction Stop
        Write-Host "📦 IntelliJ IDEA downloaded. Manual installation required."
        Add-Content "$InstallDir\setup-dev-env.log" "IntelliJ IDEA : Downloaded ($(Get-Date))"
    } catch {
        Write-Host "❌ Failed to download IntelliJ IDEA: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "IntelliJ IDEA : Failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

function Install-Git {
    param([string]$InstallDir)
    $url = "https://github.com/git-for-windows/git/releases/download/v2.51.2.windows.1/Git-2.51.2-64-bit.exe"
    $installer = "$InstallDir\git-installer.exe"
    Write-Host "Downloading Git..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing -ErrorAction Stop
        Start-Process -FilePath $installer -ArgumentList "/VERYSILENT" -Wait -ErrorAction Stop
        Write-Host "✅ Git installed successfully."
        Add-Content "$InstallDir\setup-dev-env.log" "Git : Installed ($(Get-Date))"
    } catch {
        Write-Host "❌ Failed to install Git: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "Git : Failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

function Install-NotepadPP {
    param([string]$InstallDir)
    $url = "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.6.4/npp.8.6.4.Installer.x64.exe"
    $installer = "$InstallDir\NotepadPP-Installer.exe"
    Write-Host "Downloading Notepad++..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing -ErrorAction Stop
        Start-Process -FilePath $installer -ArgumentList "/S" -Wait -ErrorAction Stop
        Write-Host "✅ Notepad++ installed successfully."
        Add-Content "$InstallDir\setup-dev-env.log" "Notepad++ : Installed ($(Get-Date))"
    } catch {
        Write-Host "❌ Failed to install Notepad++: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "Notepad++ : Failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

# -------------------------------
# 4. Uninstall Functions
# -------------------------------

function Uninstall-NotepadPP {
    Write-Host "Uninstalling Notepad++..."
    try {
        $uninstaller = "C:\Program Files\Notepad++\uninstall.exe"
        if (Test-Path $uninstaller) {
            Start-Process -FilePath $uninstaller -ArgumentList "/S" -Wait -ErrorAction Stop
            Write-Host "✅ Notepad++ uninstalled successfully."
            Add-Content "$InstallDir\setup-dev-env.log" "Notepad++ : Uninstalled ($(Get-Date))"
        } else {
            Write-Host "⚠️ Notepad++ uninstaller not found."
            Add-Content "$InstallDir\setup-dev-env.log" "Notepad++ : Uninstall failed ($(Get-Date)) - Uninstaller not found"
        }
    } catch {
        Write-Host "❌ Failed to uninstall Notepad++: $($_.Exception.Message)"
        Add-Content "$InstallDir\setup-dev-env.log" "Notepad++ : Uninstall failed ($(Get-Date)) - $($_.Exception.Message)"
    }
}

# -------------------------------
# 5. Execution Flow
# -------------------------------

if ($action -eq "install") {
    if ((Read-Host "Do you want to install Java JDK? (Y/N)") -eq "Y") { Install-JDK -InstallDir $InstallDir }
    if ((Read-Host "Do you want to install Java JRE? (Y/N)") -eq "Y") { Install-JRE -InstallDir $InstallDir }
    if ((Read-Host "Do you want to install Maven? (Y/N)") -eq "Y") { Install-Maven -InstallDir $InstallDir }
    if ((Read-Host "Do you want to install IntelliJ IDEA? (Y/N)") -eq "Y") { Install-IntelliJ -InstallDir $InstallDir }
    if ((Read-Host "Do you want to install Git? (Y/N)") -eq "Y") { Install-Git -InstallDir $InstallDir }
    if ((Read-Host "Do you want to install Notepad++? (Y/N)") -eq "Y") { Install-NotepadPP -InstallDir $InstallDir }
}
elseif ($action -eq "uninstall") {
    if ((Read-Host "Do you want to uninstall Notepad++? (Y/N)") -eq "Y") { Uninstall-NotepadPP }
    # Extend here for other uninstall functions if needed
}
else {
    Write-Host "Invalid action. Please type 'install' or 'uninstall'."
}

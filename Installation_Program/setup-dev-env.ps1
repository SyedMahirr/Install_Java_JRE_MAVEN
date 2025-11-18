# ===========================================
# DISCLAIMER: This script is provided as-is without warranty.
# It installs Java JDK, Java JRE, Maven, IntelliJ IDEA, Git, and Notepad++ on Windows.
# Use at your own risk. Verify downloads and security before running.
# Author: Syed Alam
# ===========================================

# ===========================
# CONFIGURATION
# ===========================
$LogFile   = "$PSScriptRoot\setup-dev-env.log"
$Summary   = @{}
$RetryCount = 3
$InstallDir = "C:\DevTools"

# URLs
$JavaUrl       = "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.12+7/OpenJDK17U-jdk_x64_windows_hotspot_17.0.12_7.zip"
$JreUrl        = "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.12+7/OpenJDK17U-jre_x64_windows_hotspot_17.0.12_7.zip"
$MavenUrls     = @(
    "https://dlcdn.apache.org/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip",
    "https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip"
)
$IntelliJUrls  = @(
    "https://download.jetbrains.com/idea/ideaIC-2024.2.2.exe",
    "https://download-cdn.jetbrains.com/idea/ideaIC-2024.2.2.exe"
)
$GitUrl        = "https://github.com/git-for-windows/git/releases/download/v2.51.2.windows.1/Git-2.51.2-64-bit.exe"
$NotepadPPUrls = @(
    "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.6.4/npp.8.6.4.Installer.x64.exe"
)

# ===========================
# SLEEP CONTROL
# ===========================
function Disable-Sleep {
    Log "Disabling system sleep..."
    powercfg -change -standby-timeout-ac 0
    powercfg -change -standby-timeout-dc 0
}

function Enable-Sleep {
    Log "Restoring system sleep settings..."
    powercfg -change -standby-timeout-ac 30
    powercfg -change -standby-timeout-dc 30
}

# ===========================
# COMMON FUNCTIONS
# ===========================
function Log($message) {
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    "$timestamp - $message" | Out-File -Append -FilePath $LogFile
}

function Download-File($urls, $destination, $toolName) {
    $lastError = ""
    foreach ($url in $urls) {
        for ($i = 1; $i -le $RetryCount; $i++) {
            try {
                Log "Downloading: $url (Attempt $i)"
                Invoke-WebRequest -Uri $url -OutFile $destination -UseBasicParsing
                if (Test-Path $destination) {
                    Log "$toolName download successful."
                    return $true
                }
            } catch {
                $lastError = $_.Exception.Message
                Log "$toolName download failed (Attempt $i): $lastError"
                Start-Sleep -Seconds 3
            }
        }
    }
    Write-Host "[FAILED] $toolName download after all attempts. Reason: $lastError" -ForegroundColor Red
    Log "$toolName download failed after all attempts. Reason: $lastError"
    return $false
}

function Get-Version-NewSession($command) {
    try {
        $output = powershell -NoProfile -Command $command
        return ($output | Select-Object -First 1)
    } catch {
        return "Version check failed"
    }
}

# ===========================
# INSTALL FUNCTIONS
# ===========================
function Install-Java {
    $javaZip = "$InstallDir\java.zip"
    if (Download-File @($JavaUrl) $javaZip "Java JDK") {
        Expand-Archive -Path $javaZip -DestinationPath "$InstallDir\Java" -Force
        $jdkPath = Get-ChildItem "$InstallDir\Java" | Where-Object { $_.PSIsContainer } | Select-Object -First 1
        if ($null -eq $jdkPath) {
            Write-Host "Java JDK extraction failed." -ForegroundColor Red
            Log "Java JDK extraction failed - folder not found."
            $Summary["Java JDK"] = "Failed"
            return
        }
        [Environment]::SetEnvironmentVariable("JAVA_HOME", $jdkPath.FullName, "Machine")
        $env:JAVA_HOME = $jdkPath.FullName
        $env:Path += ";$($jdkPath.FullName)\bin"
        $version = Get-Version-NewSession "java -version"
        Write-Host "Java JDK installation completed: $version" -ForegroundColor Green
        Log "Java JDK installed successfully. Version: $version"
        $Summary["Java JDK"] = "Installed ($version)"
    } else {
        $Summary["Java JDK"] = "Failed"
    }
}

function Install-JRE {
    $jreZip = "$InstallDir\jre.zip"
    if (Download-File @($JreUrl) $jreZip "Java JRE") {
        Expand-Archive -Path $jreZip -DestinationPath "$InstallDir\JRE" -Force
        $jrePath = Get-ChildItem "$InstallDir\JRE" | Where-Object { $_.PSIsContainer } | Select-Object -First 1
        if ($null -eq $jrePath) {
            Write-Host "Java JRE extraction failed." -ForegroundColor Red
            Log "Java JRE extraction failed - folder not found."
            $Summary["Java JRE"] = "Failed"
            return
        }
        [Environment]::SetEnvironmentVariable("JRE_HOME", $jrePath.FullName, "Machine")
        $env:JRE_HOME = $jrePath.FullName
        $env:Path += ";$($jrePath.FullName)\bin"
        $version = Get-Version-NewSession "java -version"
        Write-Host "Java JRE installation completed: $version" -ForegroundColor Green
        Log "Java JRE installed successfully. Version: $version"
        $Summary["Java JRE"] = "Installed ($version)"
    } else {
        $Summary["Java JRE"] = "Failed"
    }
}

function Install-Maven {
    $mavenZip = "$InstallDir\maven.zip"
    if (Download-File $MavenUrls $mavenZip "Maven") {
        Expand-Archive -Path $mavenZip -DestinationPath "$InstallDir\Maven" -Force
        $mvnPath = Get-ChildItem "$InstallDir\Maven" | Where-Object { $_.PSIsContainer } | Select-Object -First 1
        if ($null -eq $mvnPath) {
            Write-Host "Maven extraction failed." -ForegroundColor Red
            Log "Maven extraction failed - folder not found."
            $Summary["Maven"] = "Failed"
            return
        }
        [Environment]::SetEnvironmentVariable("MAVEN_HOME", $mvnPath.FullName, "Machine")
        $env:MAVEN_HOME = $mvnPath.FullName
        $env:Path += ";$($mvnPath.FullName)\bin"
        $version = Get-Version-NewSession "mvn -version"
        Write-Host "Maven installation completed: $version" -ForegroundColor Green
        Log "Maven installed successfully. Version: $version"
        $Summary["Maven"] = "Installed ($version)"
    } else {
        $Summary["Maven"] = "Failed"
    }
}

function Install-IntelliJ {
    $intelliJExe = "$InstallDir\idea.exe"
    if (Download-File $IntelliJUrls $intelliJExe "IntelliJ IDEA") {
        Write-Host "IntelliJ IDEA installer downloaded successfully." -ForegroundColor Green
        Write-Host "Please run $intelliJExe manually to complete installation." -ForegroundColor Yellow
        Log "IntelliJ IDEA installer downloaded."
        $Summary["IntelliJ IDEA"] = "Downloaded (Manual install required)"
    } else {
        $Summary["IntelliJ IDEA"] = "Failed"
    }
}

function Install-Git {
    $gitExe = "$InstallDir\git.exe"
    if (Download-File @($GitUrl) $gitExe "Git") {
        Start-Process -FilePath $gitExe -ArgumentList "/VERYSILENT" -Wait
        $version = Get-Version-NewSession "git --version"
        Write-Host "Git installation completed: $version" -ForegroundColor Green
        Log "Git installed successfully. Version: $version"
        $Summary["Git"] = "Installed ($version)"
    } else {
        $Summary["Git"] = "Failed"
    }
}

function Install-NotepadPP {
    $nppExe = "$InstallDir\npp.exe"
    if (Download-File $NotepadPPUrls $nppExe "Notepad++") {
        Start-Process -FilePath $nppExe -ArgumentList "/S" -Wait
        Write-Host "Notepad++ installation completed." -ForegroundColor Green
        Log "Notepad++ installed successfully."
        $Summary["Notepad++"] = "Installed"
    } else {
        Write-Host "Notepad++ installation failed." -ForegroundColor Red
        Log "Notepad++ installation failed."
        $Summary["Notepad++"] = "Failed"
    }
}

# ===========================
# UNINSTALL FUNCTIONS
# ===========================
function Uninstall-NotepadPP {
    Write-Host "Uninstalling Notepad++..."
    try {
        $uninstaller = "C:\Program Files\Notepad++\uninstall.exe"
        if (Test-Path $uninstaller) {
            Start-Process -FilePath $uninstaller -ArgumentList "/S" -Wait -ErrorAction Stop
            Write-Host "Notepad++ uninstalled successfully." -ForegroundColor Green
            Log "Notepad++ uninstalled successfully."
            $Summary["Notepad++"] = "Uninstalled"
        } else {
            Write-Host "Notepad++ uninstaller not found." -ForegroundColor Yellow
            Log "Notepad++ uninstall failed - uninstaller not found."
            $Summary["Notepad++"] = "Uninstall failed (Uninstaller not found)"
        }
    } catch {
        Write-Host "Failed to uninstall Notepad++: $($_.Exception.Message)" -ForegroundColor Red
        Log "Notepad++ uninstall failed. Reason: $($_.Exception.Message)"
        $Summary["Notepad++"] = "Uninstall failed"
    }
}

# ===========================
# MAIN EXECUTION
# ===========================
Clear-Host
Log "Script started."

# Ensure DevTools folder exists under C: and use only that location
$devToolsExists = Read-Host "Have you manually created C:\DevTools folder? (Y/N)"
if ($devToolsExists -eq "N") {
    if (-not (Test-Path $InstallDir)) {
        New-Item -ItemType Directory -Path $InstallDir | Out-Null
        Write-Host "Created C:\DevTools folder." -ForegroundColor Green
        Log "Created C:\DevTools folder."
    }
} elseif ($devToolsExists -eq "Y") {
    if (-not (Test-Path $InstallDir)) {
        Write-Host "You said DevTools exists, but it was not found. Creating it now..." -ForegroundColor Yellow
        New-Item -ItemType Directory -Path $InstallDir | Out-Null
        Log "Created C:\DevTools folder (user said Y but folder missing)."
    }
} else {
    Write-Host "Please answer Y or N. Exiting." -ForegroundColor Red
    Log "Invalid response to DevTools existence prompt. Exiting."
    return
}

Disable-Sleep

$choice = Read-Host "Type 'install' to set up tools or 'uninstall' to remove them"

if ($choice -eq "install") {
    if ((Read-Host "Do you want to install Java JDK? (Y/N)") -eq "Y") { Install-Java } else { $Summary["Java JDK"] = "Skipped" }
    if ((Read-Host "Do you want to install Java JRE? (Y/N)") -eq "Y") { Install-JRE } else { $Summary["Java JRE"] = "Skipped" }
    if ((Read-Host "Do you want to install Maven? (Y/N)") -eq "Y") { Install-Maven } else { $Summary["Maven"] = "Skipped" }
    if ((Read-Host "Do you want to install IntelliJ IDEA? (Y/N)") -eq "Y") { Install-IntelliJ } else { $Summary["IntelliJ IDEA"] = "Skipped" }
    if ((Read-Host "Do you want to install Git? (Y/N)") -eq "Y") { Install-Git } else { $Summary["Git"] = "Skipped" }
    if ((Read-Host "Do you want to install Notepad++? (Y/N)") -eq "Y") { Install-NotepadPP } else { $Summary["Notepad++"] = "Skipped" }
}
elseif ($choice -eq "uninstall") {
    if ((Read-Host "Do you want to uninstall Notepad++? (Y/N)") -eq "Y") { Uninstall-NotepadPP } else { $Summary["Notepad++"] = "Skipped" }
    # Add uninstall calls for other tools here if needed
}
else {
    Write-Host "Invalid choice. Please type 'install' or 'uninstall'." -ForegroundColor Red
}

Write-Host "`n===== SUMMARY ====="
foreach ($item in $Summary.Keys) {
    Write-Host "$item : $($Summary[$item])"
}
Log "Script completed."
Enable-Sleep

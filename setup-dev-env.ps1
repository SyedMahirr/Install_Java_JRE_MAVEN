# ===========================================
# DEV ENV SETUP SCRIPT (Windows)
# Installs Java JDK, Java JRE, Maven, IntelliJ IDEA, Git, Notepad++
# Adds /bin paths to system PATH and sets environment variables.
# Prevents system and display sleep during installation and restores settings after.
# Refreshes PATH for current session so version checks work immediately.
# Author: Syed Alam (Final Version)
# ===========================================

# ===========================
# CONFIGURATION
# ===========================
$LogFile = "$PSScriptRoot\setup-dev-env.log"
$Summary = @{}
$RetryCount = 3
$defaultDir = "C:\DevTools"

# ===========================
# ADMIN CHECK
# ===========================
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please run this script as Administrator." -ForegroundColor Red
    exit
}

# ===========================
# DIRECTORY CHECK WITH USER CONFIRMATION
# ===========================
$hasDevTools = Read-Host "Do you already have a DevTools directory in C:\ drive? (Y/N)"

if ($hasDevTools -eq "Y") {
    Write-Host "Using existing DevTools directory." -ForegroundColor Green
} elseif ($hasDevTools -eq "N") {
    $createChoice = Read-Host "Do you want to create a DevTools directory in C:\ drive for installations? (Y/N)"
    if ($createChoice -eq "Y") {
        New-Item -ItemType Directory -Path $defaultDir | Out-Null
        Write-Host "Directory '$defaultDir' created successfully." -ForegroundColor Green
        Log "Created directory: $defaultDir"
    } else {
        Write-Host "Proceeding without creating DevTools directory. You can specify a custom path next." -ForegroundColor Yellow
    }
}

# Prompt user for installation directory (default is C:\DevTools)
$InstallDir = Read-Host "Enter installation directory (default: $defaultDir)"
if ([string]::IsNullOrWhiteSpace($InstallDir)) { $InstallDir = $defaultDir }
if (-not (Test-Path $InstallDir)) { New-Item -ItemType Directory -Path $InstallDir | Out-Null }

# URLs
$JavaUrl      = "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.12+7/OpenJDK17U-jdk_x64_windows_hotspot_17.0.12_7.zip"
$JreUrl       = "https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.12+7/OpenJDK17U-jre_x64_windows_hotspot_17.0.12_7.zip"
$MavenUrls    = @("https://dlcdn.apache.org/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.zip")
$IntelliJUrls = @("https://download.jetbrains.com/idea/ideaIC-2024.2.2.exe","https://download-cdn.jetbrains.com/idea/ideaIC-2024.2.2.exe")
$GitUrl       = "https://github.com/git-for-windows/git/releases/download/v2.51.2.windows.1/Git-2.51.2-64-bit.exe"
$NotepadPPUrl = "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.7.4/npp.8.7.4.Installer.x64.exe"

# ===========================
# FUNCTIONS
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
                Write-Progress -Activity "Downloading $toolName" -Status "Attempt $i" -PercentComplete (($i / $RetryCount) * 100)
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

function Add-ToSystemPath($binPath) {
    $sysPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    if ($sysPath -notlike "*$binPath*") {
        [Environment]::SetEnvironmentVariable("Path", "$sysPath;$binPath", "Machine")
        Log "Added $binPath to system PATH."
    }
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine")
}

function Refresh-Environment {
    $signature = @"
[DllImport("user32.dll", SetLastError = true)]
public static extern int SendMessageTimeout(IntPtr hWnd, int Msg, IntPtr wParam, string lParam, int flags, int timeout, out IntPtr result);
"@
    Add-Type -MemberDefinition $signature -Name 'Win32SendMessageTimeout' -Namespace Win32
    [Win32.Win32SendMessageTimeout]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [IntPtr]0, "Environment", 0, 5000, [IntPtr]::Zero)
}

function Get-Version-NewSession($command) {
    try {
        $output = powershell -NoProfile -Command $command
        return ($output | Select-Object -First 1)
    } catch {
        return "Version check failed"
    }
}

function Install-ZipTool($urls, $toolName, $envName) {
    $zipFile = "$InstallDir\$toolName.zip"
    if (Download-File $urls $zipFile $toolName) {
        Expand-Archive -Path $zipFile -DestinationPath "$InstallDir\$toolName" -Force
        $toolPath = Get-ChildItem "$InstallDir\$toolName" | Where-Object { $_.PSIsContainer } | Select-Object -First 1
        [Environment]::SetEnvironmentVariable($envName, $toolPath.FullName, "Machine")
        Add-ToSystemPath "$($toolPath.FullName)\bin"

        if ($toolName -eq 'Maven') {
            $version = Get-Version-NewSession "mvn -version"
        } else {
            $version = Get-Version-NewSession "java -version"
        }

        Log "$toolName installed successfully."
        $Summary[$toolName] = "Installed ($version)"
    } else {
        $Summary[$toolName] = "Failed"
    }
}

function Install-ExeTool($urls, $toolName, $silentArgs, $checkCmd) {
    $exeFile = "$InstallDir\$toolName.exe"
    if (Download-File $urls $exeFile $toolName) {
        Start-Process -FilePath $exeFile -ArgumentList $silentArgs -Wait
        Add-ToSystemPath "C:\Program Files\$toolName\bin"
        $version = Get-Version-NewSession $checkCmd
        Log "$toolName installed successfully."
        $Summary[$toolName] = "Installed ($version)"
    } else {
        Write-Host "$toolName download failed. Please download manually from https://www.jetbrains.com/idea/download and place in $InstallDir." -ForegroundColor Yellow
        $Summary[$toolName] = "Manual download required"
    }
}

function Download-FileWithETA($url, $destination, $toolName) {
    try {
        $request = Invoke-WebRequest -Uri $url -UseBasicParsing
        $totalBytes = $request.Headers["Content-Length"]
        $reader = [System.Net.WebClient]::new()
        $reader.DownloadProgressChanged += {
            $percent = $_.ProgressPercentage
            $speed = $_.BytesReceived / ($_.TotalBytesToReceive / $_.ProgressPercentage)
            $elapsed = (Get-Date) - $startTime
            $eta = if ($percent -gt 0) { (($elapsed.TotalSeconds / $percent) * (100 - $percent)) } else { 0 }
            Write-Progress -Activity "Downloading $toolName" -Status "$percent% complete | ETA: $([math]::Round($eta)) sec" -PercentComplete $percent
        }
        $reader.DownloadFileAsync($url, $destination)
        while ($reader.IsBusy) { Start-Sleep -Milliseconds 500 }
        return $true
    } catch {
        Write-Host "[FAILED] $toolName download failed: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# ===========================
# PREVENT SYSTEM & DISPLAY SLEEP
# ===========================
Write-Host "Disabling system and display sleep temporarily..." -ForegroundColor Yellow
$originalStandby = (powercfg -query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE).Split()[-1]
$originalDisplay = (powercfg -query SCHEME_CURRENT SUB_VIDEO VIDEOIDLE).Split()[-1]
powercfg -change -standby-timeout-ac 0
powercfg -change -monitor-timeout-ac 0

# ===========================
# MAIN SCRIPT
# ===========================
Clear-Host
Log "Script started."

Write-Host "`nStarting installation process..." -ForegroundColor Cyan

if ((Read-Host "Do you want to install Java JDK? (Y/N)") -eq "Y") { Install-ZipTool @($JavaUrl) "JavaJDK" "JAVA_HOME" }
if ((Read-Host "Do you want to install Java JRE? (Y/N)") -eq "Y") { Install-ZipTool @($JreUrl) "JavaJRE" "JRE_HOME" }
if ((Read-Host "Do you want to install Maven? (Y/N)") -eq "Y") {
    Install-ZipTool $MavenUrls "Maven" "MAVEN_HOME"
    [Environment]::SetEnvironmentVariable("M2_HOME", "$InstallDir\Maven", "Machine")
}
if ((Read-Host "Do you want to install Git? (Y/N)") -eq "Y") { Install-ExeTool @($GitUrl) "Git" "/VERYSILENT" "git --version" }
if ((Read-Host "Do you want to install Notepad++? (Y/N)") -eq "Y") { Install-ExeTool @($NotepadPPUrl) "NotepadPP" "/S" "notepad++ --version" }
if ((Read-Host "Do you want to install IntelliJ IDEA? (Y/N)") -eq "Y") { Install-ExeTool $IntelliJUrls "IntelliJ" "/S" "idea64.exe --version" }

Refresh-Environment
Write-Host "`n===== INSTALLATION SUMMARY =====" -ForegroundColor Cyan
foreach ($item in $Summary.Keys) { Write-Host "$item : $($Summary[$item])" }
Log "Installation completed."
Write-Host "`nAll selected tools installed successfully. Please restart PowerShell for changes to take effect." -ForegroundColor Green

# ===========================
# RESTORE SYSTEM & DISPLAY SLEEP SETTINGS
# ===========================
Write-Host "Restoring original sleep and display settings..." -ForegroundColor Yellow
powercfg -change -standby-timeout-ac $originalStandby
powercfg -change -monitor-timeout-ac $originalDisplay
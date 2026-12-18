# ============================================================
# SystemVerilog Project - Prerequisite Setup
#
# Author:
#   Syed Zakria Ibrahim
#   Software Engineer | Embedded Systems & Digital Design
#   GitHub:   https://github.com/zakriax
#   LinkedIn: https://www.linkedin.com/in/syed-zakria-ibrahim-b36b42195/
#   Email:    zakria.ibrahim.official@gmail.com
#
# Purpose:
#   Detect and optionally install required development tools.
#   Existing installations are reused. OSS CAD Suite is downloaded
#   and extracted automatically when it is missing.
#
# Run:
#   Set-ExecutionPolicy -Scope Process Bypass
#   .\setup_prerequisites.ps1
# ============================================================

# ============================================================
# AUTOMATIC ADMINISTRATOR ELEVATION
# ============================================================

$CurrentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
$CurrentPrincipal = New-Object Security.Principal.WindowsPrincipal($CurrentIdentity)
$IsAdministrator = $CurrentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $IsAdministrator) {
    Write-Host "Administrator privileges are required." -ForegroundColor Cyan
    Write-Host "Requesting elevation. The setup will continue in a new window." -ForegroundColor Cyan
    Write-Host "This window will display the complete results when setup finishes." -ForegroundColor Cyan

    $OutputLog = Join-Path $env:TEMP ("systemverilog-setup-{0}.log" -f [guid]::NewGuid().ToString("N"))
    $ElevatedWrapper = Join-Path $env:TEMP ("systemverilog-setup-{0}.ps1" -f [guid]::NewGuid().ToString("N"))

    try {
        $PowerShellExe = (Get-Process -Id $PID).Path
        $EscapedScriptPath = $PSCommandPath.Replace("'", "''")
        $EscapedOutputLog = $OutputLog.Replace("'", "''")

        # Start-Process cannot reliably combine ShellExecute elevation with
        # standard-stream redirection. A wrapper transcript captures all output.
        $WrapperContent = @(
            "Start-Transcript -LiteralPath '$EscapedOutputLog' -Force | Out-Null"
            "try {"
            "    & '$EscapedScriptPath'"
            "}"
            "finally {"
            "    Stop-Transcript | Out-Null"
            "}"
        ) -join [Environment]::NewLine

        Set-Content -LiteralPath $ElevatedWrapper -Value $WrapperContent -Encoding UTF8 -ErrorAction Stop

        $ElevatedArguments = @(
            "-NoProfile",
            "-ExecutionPolicy", "Bypass",
            "-File", "`"$ElevatedWrapper`""
        )

        $ElevatedProcess = Start-Process -FilePath $PowerShellExe `
            -ArgumentList $ElevatedArguments `
            -Verb RunAs `
            -Wait `
            -PassThru `
            -ErrorAction Stop

        Write-Host "" 
        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host " ADMINISTRATOR SETUP RESULTS" -ForegroundColor Cyan
        Write-Host "============================================================" -ForegroundColor Cyan

        if (Test-Path -LiteralPath $OutputLog -PathType Leaf) {
            $CapturedOutput = Get-Content -LiteralPath $OutputLog -Raw
            if (-not [string]::IsNullOrEmpty($CapturedOutput)) {
                Write-Host $CapturedOutput
            }
        }

        Write-Host "" 
        if ($ElevatedProcess.ExitCode -eq 0) {
            Write-Host "The elevated setup process has completed." -ForegroundColor Green
        }
        else {
            Write-Host "The elevated setup process exited with code $($ElevatedProcess.ExitCode)." -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "Administrator elevation was cancelled or could not be started: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "No elevated setup process was completed." -ForegroundColor Yellow
        exit 1
    }
    finally {
        Remove-Item -LiteralPath $ElevatedWrapper, $OutputLog -Force -ErrorAction SilentlyContinue
    }

    return
}

Write-Host "Running with Administrator privileges." -ForegroundColor Green

$ErrorActionPreference = "Continue"

$OssCadRoot = "C:\Program Files\oss-cad-suite"
$MsysRoot = "C:\msys64"

$OssCadBin = Join-Path $OssCadRoot "bin"
$OssCadLib = Join-Path $OssCadRoot "lib"
$MsysMake = Join-Path $MsysRoot "usr\bin\make.exe"
$MsysBash = Join-Path $MsysRoot "usr\bin\bash.exe"
$MsysAwk = Join-Path $MsysRoot "usr\bin\awk.exe"
$UcrtGpp = Join-Path $MsysRoot "ucrt64\bin\g++.exe"

$VSCodeExtension = "mshr-h.VerilogHDL"
$OssCadDownloadUrl = "https://github.com/YosysHQ/oss-cad-suite-build"
$OssCadLatestReleaseApi = "https://api.github.com/repos/YosysHQ/oss-cad-suite-build/releases/latest"
$MsysDownloadUrl = "https://www.msys2.org/"

# ============================================================
# HELPER FUNCTIONS
# ============================================================

function Write-Section {
    param([string]$Message)

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host " $Message" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan
}

function Get-VSCodeCliPath {

    $Candidates = @(
        (Join-Path $env:LOCALAPPDATA "Programs\Microsoft VS Code\bin\code.cmd"),
        (Join-Path $env:ProgramFiles "Microsoft VS Code\bin\code.cmd")
    )

    if (${env:ProgramFiles(x86)}) {
        $Candidates += Join-Path ${env:ProgramFiles(x86)} "Microsoft VS Code\bin\code.cmd"
    }

    foreach ($Candidate in $Candidates) {

        if ($Candidate -and (Test-Path -LiteralPath $Candidate -PathType Leaf)) {
            return $Candidate
        }
    }

    $Command = Get-Command "code" -ErrorAction SilentlyContinue

    if ($Command) {
        return $Command.Source
    }

    return $null
}

function Get-VSCodePath {

    $Candidates = @(
        (Join-Path $env:LOCALAPPDATA "Programs\Microsoft VS Code\Code.exe"),
        (Join-Path $env:ProgramFiles "Microsoft VS Code\Code.exe")
    )

    if (${env:ProgramFiles(x86)}) {
        $Candidates += Join-Path ${env:ProgramFiles(x86)} "Microsoft VS Code\Code.exe"
    }

    foreach ($Candidate in $Candidates) {

        if ($Candidate -and (Test-Path -LiteralPath $Candidate -PathType Leaf)) {
            return $Candidate
        }
    }

    return $null
}

function Test-Command {
    param([string]$Name)

    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Get-CommandPath {
    param([string]$Name)

    $Command = Get-Command $Name -ErrorAction SilentlyContinue

    if ($Command) {
        return $Command.Source
    }

    return $null
}

function Read-YesNo {
    param(
        [string]$Question,
        [bool]$DefaultYes = $false
    )

    $Suffix = if ($DefaultYes) { "[Y/n]" } else { "[y/N]" }

    $Answer = Read-Host "$Question $Suffix"

    if ([string]::IsNullOrWhiteSpace($Answer)) {
        return $DefaultYes
    }

    return ($Answer.Trim().ToLowerInvariant() -in @("y", "yes"))
}

function Add-UserPathEntry {
    param([string]$PathToAdd)

    if (-not (Test-Path -LiteralPath $PathToAdd -PathType Container)) {
        Write-Host "Directory not found: $PathToAdd" -ForegroundColor Yellow
        return
    }

    # Update persistent User PATH.

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")

    $Entries = @(
        $UserPath -split ";" |
        Where-Object { $_.Trim() -ne "" }
    )

    $Exists = $Entries | Where-Object {
        $_.Trim().TrimEnd("\") -ieq $PathToAdd.TrimEnd("\")
    }

    if ($Exists) {

        Write-Host "Already in user PATH: $PathToAdd" -ForegroundColor DarkGray

    }
    else {

        if ([string]::IsNullOrWhiteSpace($UserPath)) {
            $NewPath = $PathToAdd
        }
        else {
            $NewPath = "$UserPath;$PathToAdd"
        }

        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")

        Write-Host "Added to user PATH: $PathToAdd" -ForegroundColor Green

    }

    # Independently update current PowerShell session PATH.

    $SessionEntries = @(
        $env:Path -split ";" |
        Where-Object { $_.Trim() -ne "" }
    )

    $SessionExists = $SessionEntries | Where-Object {
        $_.Trim().TrimEnd("\") -ieq $PathToAdd.TrimEnd("\")
    }

    if (-not $SessionExists) {

        if ([string]::IsNullOrWhiteSpace($env:Path)) {
            $env:Path = $PathToAdd
        }
        else {
            $env:Path = "$env:Path;$PathToAdd"
        }

        Write-Host "Added to current session PATH: $PathToAdd" -ForegroundColor Green

    }
}

function Install-WithWinget {
    param(
        [string]$PackageId,
        [string]$DisplayName
    )

    if (-not (Test-Command "winget")) {

        Write-Host "winget is unavailable. Install $DisplayName manually." -ForegroundColor Yellow
        return

    }

    if (-not (Read-YesNo "Install $DisplayName using winget?")) {

        Write-Host "Skipped $DisplayName." -ForegroundColor Yellow
        return

    }

    Write-Host "Installing $DisplayName..." -ForegroundColor Cyan

    & winget install --id $PackageId --exact --silent --accept-package-agreements --accept-source-agreements

    $InstallExitCode = $LASTEXITCODE

    if ($InstallExitCode -eq 0) {

        Write-Host "$DisplayName installation command completed." -ForegroundColor Green

    }
    else {

        Write-Host "Installation failed or requires manual attention." -ForegroundColor Yellow

    }
}

function Get-VerilatorPath {

    $LegacyOssCadRoot = "C:\Program Files\oss-cad-suite"

    $Candidates = @(
        (Join-Path $OssCadRoot "bin\verilator_bin.exe"),
        (Join-Path $OssCadRoot "bin\verilator.exe"),
        (Join-Path $LegacyOssCadRoot "bin\verilator_bin.exe"),
        (Join-Path $LegacyOssCadRoot "bin\verilator.exe")
    )

    foreach ($Candidate in $Candidates) {

        if (Test-Path -LiteralPath $Candidate -PathType Leaf) {
            return $Candidate
        }
    }

    $Command = Get-Command "verilator_bin.exe" -ErrorAction SilentlyContinue

    if ($Command) {
        return $Command.Source
    }

    $Command = Get-Command "verilator.exe" -ErrorAction SilentlyContinue

    if ($Command) {
        return $Command.Source
    }

    return $null
}

function Get-GtkWavePath {

    $LegacyOssCadRoot = "C:\Program Files\oss-cad-suite"

    $Candidates = @(
        (Join-Path $OssCadRoot "bin\gtkwave.exe"),
        (Join-Path $OssCadRoot "bin\gtkwave\bin\gtkwave.exe"),
        (Join-Path $LegacyOssCadRoot "bin\gtkwave.exe"),
        (Join-Path $LegacyOssCadRoot "bin\gtkwave\bin\gtkwave.exe")
    )

    foreach ($Candidate in $Candidates) {

        if (Test-Path -LiteralPath $Candidate -PathType Leaf) {
            return $Candidate
        }
    }

    $Command = Get-Command "gtkwave.exe" -ErrorAction SilentlyContinue

    if ($Command) {
        return $Command.Source
    }

    return $null
}

function Install-OssCadSuite {

    Write-Host "The latest Windows x64 .tgz release will be downloaded from the official GitHub releases." -ForegroundColor Cyan
    Write-Host "Installation directory: $OssCadRoot"

    if (-not (Read-YesNo "Download and install OSS CAD Suite automatically?")) {
        Write-Host "Skipped OSS CAD Suite installation." -ForegroundColor Yellow
        return $false
    }

    $DownloadDirectory = Join-Path $env:USERPROFILE "Downloads"
    $ExtractParent = Split-Path $OssCadRoot -Parent

    try {

        Write-Host "Retrieving the latest OSS CAD Suite release information..." -ForegroundColor Cyan

        $Release = Invoke-RestMethod -Uri $OssCadLatestReleaseApi -Headers @{
            "Accept" = "application/vnd.github+json"
            "User-Agent" = "SystemVerilog-Project-Prerequisite-Setup"
        } -ErrorAction Stop

        $Asset = $Release.assets |
            Where-Object { $_.name -match '^oss-cad-suite-windows-x64-\d{8}\.tgz$' } |
            Select-Object -First 1

        if (-not $Asset) {
            throw "The latest GitHub release does not contain the expected Windows x64 .tgz archive."
        }

        New-Item -ItemType Directory -Path $DownloadDirectory -Force -ErrorAction Stop | Out-Null
        New-Item -ItemType Directory -Path $ExtractParent -Force -ErrorAction Stop | Out-Null

        $ArchivePath = Join-Path $DownloadDirectory $Asset.name

        Write-Host "Release: $($Release.tag_name)" -ForegroundColor Green
        Write-Host "Archive location: $ArchivePath" -ForegroundColor Cyan

        if (Test-Path -LiteralPath $ArchivePath -PathType Leaf) {
            Write-Host "A previously downloaded archive was found. Reusing it." -ForegroundColor Green
        }
        else {
            $PartialArchivePath = "$ArchivePath.download"

            if (Test-Path -LiteralPath $PartialArchivePath -PathType Leaf) {
                Remove-Item -LiteralPath $PartialArchivePath -Force -ErrorAction SilentlyContinue
            }

            Write-Host "Downloading: $($Asset.name)" -ForegroundColor Cyan
            Invoke-WebRequest -Uri $Asset.browser_download_url -OutFile $PartialArchivePath -UseBasicParsing -ErrorAction Stop

            if (-not (Test-Path -LiteralPath $PartialArchivePath -PathType Leaf)) {
                throw "The OSS CAD Suite archive download did not produce a file."
            }

            Move-Item -LiteralPath $PartialArchivePath -Destination $ArchivePath -Force -ErrorAction Stop
        }

        if (-not (Test-Path -LiteralPath $ArchivePath -PathType Leaf)) {
            throw "The OSS CAD Suite archive is unavailable after the download attempt."
        }

        if ($Asset.digest -and $Asset.digest.StartsWith("sha256:")) {
            Write-Host "Verifying downloaded archive..." -ForegroundColor Cyan
            $ExpectedHash = $Asset.digest.Substring(7).ToUpperInvariant()
            $ActualHash = (Get-FileHash -LiteralPath $ArchivePath -Algorithm SHA256).Hash.ToUpperInvariant()

            if ($ActualHash -ne $ExpectedHash) {
                throw "OSS CAD Suite archive SHA-256 verification failed. The downloaded file will not be extracted."
            }

            Write-Host "SHA-256 verification passed." -ForegroundColor Green
        }
        else {
            Write-Host "GitHub did not provide a SHA-256 digest for this asset; continuing without hash verification." -ForegroundColor Yellow
        }

        Write-Host "Extracting OSS CAD Suite. This may take several minutes..." -ForegroundColor Cyan

        $TarCommand = Get-Command "tar.exe" -ErrorAction SilentlyContinue
        if (-not $TarCommand) {
            $TarCommand = Get-Command "tar" -ErrorAction SilentlyContinue
        }

        if (-not $TarCommand) {
            throw "Windows tar.exe was not found. Install a Windows version that includes tar.exe, then run this script again."
        }

        & $TarCommand.Source -xzf $ArchivePath -C $ExtractParent
        $ExtractExitCode = $LASTEXITCODE

        if ($ExtractExitCode -ne 0) {
            throw "OSS CAD Suite extraction failed with exit code $ExtractExitCode."
        }

        $InstalledVerilator = Get-VerilatorPath
        $InstalledGtkWave = Get-GtkWavePath

        if (-not $InstalledVerilator -or -not $InstalledGtkWave) {
            throw "Extraction finished, but Verilator and/or GTKWave could not be found in the expected installation directory."
        }

        Write-Host "OSS CAD Suite installation completed successfully." -ForegroundColor Green
        Write-Host "Verilator: $InstalledVerilator" -ForegroundColor Green
        Write-Host "GTKWave:   $InstalledGtkWave" -ForegroundColor Green

        return $true

    }
    catch {

        Write-Host "OSS CAD Suite automatic installation failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "You can download the Windows x64 release manually from:" -ForegroundColor Yellow
        Write-Host $OssCadDownloadUrl -ForegroundColor Yellow
        return $false

    }
    finally {

        # Keep the downloaded archive in the user's Downloads folder.
        Write-Host "The OSS CAD Suite archive is retained in: $DownloadDirectory" -ForegroundColor DarkGray

    }
}

function Test-Executable {
    param(
        [string]$ExecutablePath,
        [string[]]$Arguments
    )

    if (-not $ExecutablePath -or -not (Test-Path -LiteralPath $ExecutablePath -PathType Leaf)) {

        return [PSCustomObject]@{
            Success = $false
            ExitCode = $null
            Output = "Executable not found."
        }

    }

    try {

        $global:LASTEXITCODE = 0

        $Output = @(
            & $ExecutablePath @Arguments 2>&1
        )

        $ExitCode = $LASTEXITCODE

        return [PSCustomObject]@{
            Success = ($ExitCode -eq 0)
            ExitCode = $ExitCode
            Output = ($Output | Out-String).Trim()
        }

    }
    catch {

        return [PSCustomObject]@{
            Success = $false
            ExitCode = $null
            Output = $_.Exception.Message
        }

    }
}

function Add-VerificationResult {
    param(
        [string]$Tool,
        [string]$Status,
        [string]$Path
    )

    return [PSCustomObject]@{
        Tool = $Tool
        Status = $Status
        Path = $Path
    }
}

# ============================================================
# 1. OPERATING SYSTEM CHECK
# ============================================================

Write-Section "1. Checking Operating System"

try {

    $OS = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop

    Write-Host "Operating System : $($OS.Caption)"
    Write-Host "Version          : $($OS.Version)"

    if ($OS.Caption -notmatch "Windows 10|Windows 11") {
        Write-Host "This setup is designed for Windows 10/11." -ForegroundColor Yellow
    }

}
catch {

    Write-Host "Unable to retrieve operating system information." -ForegroundColor Yellow

}

# ============================================================
# 2. PACKAGE MANAGER CHECK
# ============================================================

Write-Section "2. Checking Package Manager"

if (Test-Command "winget") {

    Write-Host "winget is available." -ForegroundColor Green

}
else {

    Write-Host "winget is unavailable. Manual installation may be required." -ForegroundColor Yellow

}

# ============================================================
# 3. GIT
# ============================================================

Write-Section "3. Checking Git"

if (Test-Command "git") {

    git --version

}
else {

    Write-Host "Git is missing." -ForegroundColor Yellow

    Install-WithWinget -PackageId "Git.Git" -DisplayName "Git for Windows"

    if (Test-Command "git") {
        Write-Host "Git installation detected." -ForegroundColor Green
        git --version
    }

}

# ============================================================
# 4. VISUAL STUDIO CODE
# ============================================================

Write-Section "4. Checking Visual Studio Code"

$VSCodeCliPath = Get-VSCodeCliPath
$VSCodePath = Get-VSCodePath

if ($VSCodeCliPath -or $VSCodePath) {

    Write-Host "Visual Studio Code detected." -ForegroundColor Green

    if ($VSCodePath) {
        Write-Host "Installation: $VSCodePath"
    }

}
else {

    Write-Host "Visual Studio Code is missing." -ForegroundColor Yellow

    Install-WithWinget -PackageId "Microsoft.VisualStudioCode" -DisplayName "Visual Studio Code"

    $VSCodeCliPath = Get-VSCodeCliPath
    $VSCodePath = Get-VSCodePath

    if ($VSCodeCliPath -or $VSCodePath) {
        Write-Host "Visual Studio Code installation detected." -ForegroundColor Green
    }

}

# ============================================================
# 5. VISUAL STUDIO CODE EXTENSIONS
# ============================================================

Write-Section "5. Checking VS Code Extensions"

$VSCodeCliPath = Get-VSCodeCliPath

if (-not $VSCodeCliPath) {

    Write-Host "VS Code CLI is unavailable." -ForegroundColor Yellow
    Write-Host "Cannot check or install VS Code extensions."

}
else {

    Write-Host "VS Code CLI detected: $VSCodeCliPath" -ForegroundColor Green

    $InstalledExtensions = @(
        & $VSCodeCliPath --list-extensions 2>$null
    )

    $ExtensionExitCode = $LASTEXITCODE

    if ($ExtensionExitCode -ne 0) {

        Write-Host "Unable to retrieve installed VS Code extensions." -ForegroundColor Yellow

    }
    elseif ($InstalledExtensions -contains $VSCodeExtension) {

        Write-Host "SystemVerilog extension already installed." -ForegroundColor Green

    }
    else {

        Write-Host "SystemVerilog extension is missing." -ForegroundColor Yellow

        if (Read-YesNo "Install Verilog-HDL/SystemVerilog VS Code extension?") {

            Write-Host "Installing SystemVerilog extension..." -ForegroundColor Cyan

            & $VSCodeCliPath --install-extension $VSCodeExtension

            $ExtensionInstallExitCode = $LASTEXITCODE

            if ($ExtensionInstallExitCode -eq 0) {

                Write-Host "Extension installation command completed." -ForegroundColor Green

            }
            else {

                Write-Host "Extension installation failed or requires manual attention." -ForegroundColor Yellow

            }

        }
        else {

            Write-Host "Skipped SystemVerilog extension installation." -ForegroundColor Yellow

        }

    }

}

# ============================================================
# 6. OSS CAD SUITE
# ============================================================

Write-Section "6. Checking OSS CAD Suite"

$VerilatorPath = Get-VerilatorPath
$GtkWavePath = Get-GtkWavePath

if (-not $VerilatorPath -or -not $GtkWavePath) {

    Write-Host "OSS CAD Suite is missing or incomplete." -ForegroundColor Yellow
    Install-OssCadSuite | Out-Null

    $VerilatorPath = Get-VerilatorPath
    $GtkWavePath = Get-GtkWavePath

}

if ($VerilatorPath) {

    Write-Host "Verilator detected: $VerilatorPath" -ForegroundColor Green
    & $VerilatorPath --version

}
else {

    Write-Host "Verilator is unavailable." -ForegroundColor Yellow

}

if ($GtkWavePath) {

    Write-Host "GTKWave detected: $GtkWavePath" -ForegroundColor Green

}
else {

    Write-Host "GTKWave is unavailable." -ForegroundColor Yellow

}

# Use the installation that was actually detected, including legacy locations.
if ($VerilatorPath) {
    $OssCadRoot = Split-Path (Split-Path $VerilatorPath -Parent) -Parent
}
elseif ($GtkWavePath) {
    $OssCadRoot = Split-Path (Split-Path $GtkWavePath -Parent) -Parent
}

$OssCadBin = Join-Path $OssCadRoot "bin"
$OssCadLib = Join-Path $OssCadRoot "lib"

# ============================================================
# 7. MSYS2
# ============================================================

Write-Section "7. Checking MSYS2"

if (-not (Test-Path -LiteralPath $MsysBash -PathType Leaf)) {

    Write-Host "MSYS2 is missing." -ForegroundColor Yellow

    Install-WithWinget -PackageId "MSYS2.MSYS2" -DisplayName "MSYS2"

}

if (Test-Path -LiteralPath $MsysBash -PathType Leaf) {

    Write-Host "MSYS2 detected at $MsysRoot" -ForegroundColor Green

}
else {

    Write-Host "MSYS2 is still unavailable." -ForegroundColor Yellow
    Write-Host "Download: $MsysDownloadUrl"

}

# ============================================================
# 8. GNU MAKE, G++, AND AWK
# ============================================================

Write-Section "8. Checking GNU Make, G++, and AWK"

if (Test-Path -LiteralPath $MsysBash -PathType Leaf) {

    $MakeMissing = -not (Test-Path -LiteralPath $MsysMake -PathType Leaf)
    $GppMissing = -not (Test-Path -LiteralPath $UcrtGpp -PathType Leaf)
    $AwkMissing = -not (Test-Path -LiteralPath $MsysAwk -PathType Leaf)

    if ($MakeMissing -or $GppMissing -or $AwkMissing) {

        Write-Host "One or more required MSYS2 tools are missing." -ForegroundColor Yellow

        if ($MakeMissing) {
            Write-Host "Missing: GNU Make" -ForegroundColor Yellow
        }

        if ($GppMissing) {
            Write-Host "Missing: UCRT64 G++" -ForegroundColor Yellow
        }

        if ($AwkMissing) {
            Write-Host "Missing: AWK" -ForegroundColor Yellow
        }

        if (Read-YesNo "Update MSYS2 and install the required packages?") {

            Write-Host ""
            Write-Host "Updating MSYS2 system packages..." -ForegroundColor Cyan
            Write-Host "This may require closing MSYS2 and running this script again." -ForegroundColor Yellow

            & $MsysBash -lc "pacman -Syu"

            $UpdateExitCode = $LASTEXITCODE

            if ($UpdateExitCode -ne 0) {

                Write-Host "MSYS2 update did not complete successfully." -ForegroundColor Yellow
                Write-Host "If MSYS2 requested a restart, close its processes and run this script again."
                Write-Host "Otherwise, open the MSYS2 UCRT64 terminal, run pacman -Syu, and retry."

            }
            else {

                Write-Host "MSYS2 system update completed." -ForegroundColor Green

                Write-Host "Installing required MSYS2 packages..." -ForegroundColor Cyan

                & $MsysBash -lc "pacman -S --needed --noconfirm make gawk mingw-w64-ucrt-x86_64-gcc"

                $PackageInstallExitCode = $LASTEXITCODE

                if ($PackageInstallExitCode -ne 0) {

                    Write-Host "Package installation did not complete." -ForegroundColor Yellow
                    Write-Host "Open MSYS2 UCRT64, run pacman -Syu, and retry."

                }
                else {

                    Write-Host "MSYS2 package installation completed." -ForegroundColor Green

                }

            }

        }
        else {

            Write-Host "Skipped missing MSYS2 tool installation." -ForegroundColor Yellow

        }

    }
    else {

        Write-Host "GNU Make detected." -ForegroundColor Green
        Write-Host "G++ detected." -ForegroundColor Green
        Write-Host "AWK detected." -ForegroundColor Green

    }

}
else {

    Write-Host "Cannot check GNU Make, G++, or AWK because MSYS2 is unavailable." -ForegroundColor Yellow

}

# ============================================================
# 9. CONFIGURE USER PATH
# ============================================================

Write-Section "9. Configuring User PATH"

$MsysUsrBin = Join-Path $MsysRoot "usr\bin"
$MsysUcrtBin = Join-Path $MsysRoot "ucrt64\bin"

Add-UserPathEntry -PathToAdd $OssCadBin
Add-UserPathEntry -PathToAdd $OssCadLib
Add-UserPathEntry -PathToAdd $MsysUsrBin
Add-UserPathEntry -PathToAdd $MsysUcrtBin

Write-Host ""
Write-Host "PATH configuration completed where directories were available."
Write-Host "Open a NEW PowerShell window to use updated PATH entries."

# ============================================================
# 10. FINAL VERIFICATION
# ============================================================

Write-Section "10. Final Toolchain Verification"

$Results = @()

# ------------------------------------------------------------
# Verilator
# ------------------------------------------------------------

$VerilatorPath = Get-VerilatorPath

if ($VerilatorPath) {

    $Test = Test-Executable -ExecutablePath $VerilatorPath -Arguments @("--version")

    if ($Test.Success) {
        $Results += Add-VerificationResult "Verilator" "FOUND" $VerilatorPath
    }
    else {
        $Results += Add-VerificationResult "Verilator" "ERROR" $VerilatorPath
    }

}
else {

    $Results += Add-VerificationResult "Verilator" "MISSING" "Install OSS CAD Suite"

}

# ------------------------------------------------------------
# GTKWave
# ------------------------------------------------------------

$GtkWavePath = Get-GtkWavePath

if ($GtkWavePath -and (Test-Path -LiteralPath $GtkWavePath -PathType Leaf)) {

    $Results += Add-VerificationResult "GTKWave" "FOUND" $GtkWavePath

}
else {

    $Results += Add-VerificationResult "GTKWave" "MISSING" "Install OSS CAD Suite"

}

# ------------------------------------------------------------
# GNU Make
# ------------------------------------------------------------

$MakePath = $null

if (Test-Path -LiteralPath $MsysMake -PathType Leaf) {
    $MakePath = $MsysMake
}
else {
    $MakePath = Get-CommandPath "make"
}

if ($MakePath) {

    $Test = Test-Executable -ExecutablePath $MakePath -Arguments @("--version")

    if ($Test.Success) {
        $Results += Add-VerificationResult "GNU Make" "FOUND" $MakePath
    }
    else {
        $Results += Add-VerificationResult "GNU Make" "ERROR" $MakePath
    }

}
else {

    $Results += Add-VerificationResult "GNU Make" "MISSING" "Install through MSYS2"

}

# ------------------------------------------------------------
# G++
# ------------------------------------------------------------

$GppPath = $null

if (Test-Path -LiteralPath $UcrtGpp -PathType Leaf) {
    $GppPath = $UcrtGpp
}
else {
    $GppPath = Get-CommandPath "g++"
}

if ($GppPath) {

    $Test = Test-Executable -ExecutablePath $GppPath -Arguments @("--version")

    if ($Test.Success) {
        $Results += Add-VerificationResult "G++" "FOUND" $GppPath
    }
    else {
        $Results += Add-VerificationResult "G++" "ERROR" $GppPath
    }

}
else {

    $Results += Add-VerificationResult "G++" "MISSING" "Install MSYS2 UCRT64 GCC"

}

# ------------------------------------------------------------
# AWK
# ------------------------------------------------------------

$AwkPath = $null

if (Test-Path -LiteralPath $MsysAwk -PathType Leaf) {
    $AwkPath = $MsysAwk
}
else {
    $AwkPath = Get-CommandPath "awk"
}

if ($AwkPath) {

    $Test = Test-Executable -ExecutablePath $AwkPath -Arguments @("--version")

    if ($Test.Success) {
        $Results += Add-VerificationResult "AWK" "FOUND" $AwkPath
    }
    else {
        $Results += Add-VerificationResult "AWK" "ERROR" $AwkPath
    }

}
else {

    $Results += Add-VerificationResult "AWK" "MISSING" "Install GAWK through MSYS2"

}

# ------------------------------------------------------------
# Git
# ------------------------------------------------------------

$GitPath = Get-CommandPath "git"

if ($GitPath) {

    $Test = Test-Executable -ExecutablePath $GitPath -Arguments @("--version")

    if ($Test.Success) {
        $Results += Add-VerificationResult "Git" "FOUND" $GitPath
    }
    else {
        $Results += Add-VerificationResult "Git" "ERROR" $GitPath
    }

}
else {

    $Results += Add-VerificationResult "Git" "OPTIONAL / MISSING" "Install Git for version control"

}

# ------------------------------------------------------------
# Visual Studio Code
# ------------------------------------------------------------

$VSCodeCliPath = Get-VSCodeCliPath
$VSCodePath = Get-VSCodePath

if ($VSCodeCliPath -or $VSCodePath) {

    $VSCodeLocation = if ($VSCodePath) { $VSCodePath } else { $VSCodeCliPath }

    $Results += Add-VerificationResult "Visual Studio Code" "FOUND" $VSCodeLocation

}
else {

    $Results += Add-VerificationResult "Visual Studio Code" "MISSING" "Install Visual Studio Code"

}

# ------------------------------------------------------------
# VS Code SystemVerilog Extension
# ------------------------------------------------------------

$VSCodeCliPath = Get-VSCodeCliPath

if ($VSCodeCliPath) {

    $InstalledExtensions = @(
        & $VSCodeCliPath --list-extensions 2>$null
    )

    $ExtensionExitCode = $LASTEXITCODE

    if ($ExtensionExitCode -ne 0) {

        $Results += Add-VerificationResult "SystemVerilog VS Code Extension" "UNVERIFIED" "Unable to list extensions"

    }
    elseif ($InstalledExtensions -contains $VSCodeExtension) {

        $Results += Add-VerificationResult "SystemVerilog VS Code Extension" "FOUND" $VSCodeExtension

    }
    else {

        $Results += Add-VerificationResult "SystemVerilog VS Code Extension" "MISSING" "Install $VSCodeExtension"

    }

}
else {

    $Results += Add-VerificationResult "SystemVerilog VS Code Extension" "UNVERIFIED" "VS Code CLI unavailable"

}

# ------------------------------------------------------------
# Display Verification Results
# ------------------------------------------------------------

Write-Host ""

$Results | Format-Table -AutoSize

$MissingRequired = @(
    $Results | Where-Object {
        $_.Tool -in @("Verilator", "GTKWave", "GNU Make", "G++", "AWK") -and
        $_.Status -ne "FOUND"
    }
)

Write-Host ""

if ($MissingRequired.Count -eq 0) {

    Write-Host "All required build tools appear to be installed and operational." -ForegroundColor Green

}
else {

    Write-Host "Some required tools are missing or not working." -ForegroundColor Yellow
    Write-Host "Review the verification table and resolve the reported issues."

}

Write-Host ""
Write-Host "Prerequisite setup check completed." -ForegroundColor Cyan
Write-Host "No existing software was uninstalled."
Write-Host "Refer to INSTALLATION.md for additional configuration instructions."

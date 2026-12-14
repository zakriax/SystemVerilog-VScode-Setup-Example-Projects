# ============================================================
# SystemVerilog Project - Prerequisite Setup
# Author: Syed Zakria Ibrahim - Software Engineer
#
# Purpose:
#   Detect and optionally install required development tools.
#   Existing installations are reused.
#
# Run:
#   Set-ExecutionPolicy -Scope Process Bypass
#   .\setup_prerequisites.ps1
# ============================================================

$ErrorActionPreference = "Continue"

$OssCadRoot = "C:\Program Files\oss-cad-suite"
$MsysRoot = "C:\msys64"

$MsysMake = Join-Path $MsysRoot "usr\bin\make.exe"
$MsysBash = Join-Path $MsysRoot "usr\bin\bash.exe"
$UcrtGpp = Join-Path $MsysRoot "ucrt64\bin\g++.exe"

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
        (Join-Path $env:ProgramFiles "Microsoft VS Code\bin\code.cmd"),
        (Join-Path ${env:ProgramFiles(x86)} "Microsoft VS Code\bin\code.cmd")
    )

    foreach ($Candidate in $Candidates) {
        if (Test-Path -LiteralPath $Candidate -PathType Leaf) {
            return $Candidate
        }
    }

    $Command = Get-Command "code" -ErrorAction SilentlyContinue

    if ($Command) {
        return $Command.Source
    }

    return $null
}

function Test-Command {
    param([string]$Name)

    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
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

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")

    $Entries = @(
        $UserPath -split ";" |
        Where-Object { $_.Trim() -ne "" }
    )

    $Exists = $Entries | Where-Object {
        $_.TrimEnd("\") -ieq $PathToAdd.TrimEnd("\")
    }

    if ($Exists) {
        Write-Host "Already in user PATH: $PathToAdd" -ForegroundColor DarkGray
        return
    }

    if ([string]::IsNullOrWhiteSpace($UserPath)) {
        $NewPath = $PathToAdd
    }
    else {
        $NewPath = "$UserPath;$PathToAdd"
    }

    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")

    # Update current PowerShell session as well.
    $env:Path = "$env:Path;$PathToAdd"

    Write-Host "Added to user PATH: $PathToAdd" -ForegroundColor Green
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

    if ($LASTEXITCODE -eq 0) {
        Write-Host "$DisplayName installation command completed." -ForegroundColor Green
    }
    else {
        Write-Host "Installation failed or requires manual attention." -ForegroundColor Yellow
    }
}

function Get-VerilatorPath {

    $Candidates = @(
        (Join-Path $OssCadRoot "bin\verilator_bin.exe"),
        (Join-Path $OssCadRoot "bin\verilator.exe")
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

    $Candidates = @(
        (Join-Path $OssCadRoot "bin\gtkwave.exe"),
        (Join-Path $OssCadRoot "bin\gtkwave\bin\gtkwave.exe")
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

# ============================================================
# 1. OPERATING SYSTEM CHECK
# ============================================================

Write-Section "1. Checking Operating System"

$OS = Get-CimInstance Win32_OperatingSystem

Write-Host "Operating System : $($OS.Caption)"
Write-Host "Version          : $($OS.Version)"

if ($OS.Caption -notmatch "Windows 10|Windows 11") {
    Write-Host "This setup is designed for Windows 10/11." -ForegroundColor Yellow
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
}

# ============================================================
# 4. VISUAL STUDIO CODE
# ============================================================

Write-Section "4. Checking Visual Studio Code"

$VSCodeDetected = (
    (Test-Command "code") -or
    (Test-Path "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe") -or
    (Test-Path "$env:ProgramFiles\Microsoft VS Code\Code.exe")
)

if ($VSCodeDetected) {
    Write-Host "Visual Studio Code detected." -ForegroundColor Green
}
else {
    Write-Host "Visual Studio Code is missing." -ForegroundColor Yellow

    Install-WithWinget -PackageId "Microsoft.VisualStudioCode" -DisplayName "Visual Studio Code"
}

# ============================================================
# 5. VISUAL STUDIO CODE EXTENSIONS
# ============================================================

Write-Section "5. Checking VS Code Extensions"

$VSCodeExtension = "mshr-h.VerilogHDL"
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

    if ($LASTEXITCODE -ne 0) {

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

            if ($LASTEXITCODE -eq 0) {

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

if ($VerilatorPath) {
    Write-Host "Verilator detected: $VerilatorPath" -ForegroundColor Green

    & $VerilatorPath --version
}
else {
    Write-Host "Verilator is missing." -ForegroundColor Yellow
    Write-Host "Download OSS CAD Suite:"
    Write-Host "https://github.com/YosysHQ/oss-cad-suite-build"

    if (Read-YesNo "Open OSS CAD Suite download page?") {
        Start-Process "https://github.com/YosysHQ/oss-cad-suite-build"
    }
}

if ($GtkWavePath) {
    Write-Host "GTKWave detected: $GtkWavePath" -ForegroundColor Green
}
else {
    Write-Host "GTKWave is missing." -ForegroundColor Yellow
    Write-Host "GTKWave is included in OSS CAD Suite distributions."
}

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
    Write-Host "Download: https://www.msys2.org/"

}

# ============================================================
# 8. GNU MAKE AND G++
# ============================================================

Write-Section "8. Checking GNU Make and G++"

if (Test-Path -LiteralPath $MsysBash -PathType Leaf) {

    $MakeMissing = -not (Test-Path -LiteralPath $MsysMake -PathType Leaf)
    $GppMissing = -not (Test-Path -LiteralPath $UcrtGpp -PathType Leaf)

    if ($MakeMissing -or $GppMissing) {

        Write-Host "GNU Make and/or G++ are missing." -ForegroundColor Yellow

        if (Read-YesNo "Install GNU Make and UCRT64 GCC/G++ using MSYS2?") {

            Write-Host "Installing required MSYS2 packages..." -ForegroundColor Cyan

            & $MsysBash -lc "pacman -S --needed --noconfirm make mingw-w64-ucrt-x86_64-gcc"

            if ($LASTEXITCODE -ne 0) {
                Write-Host "Package installation did not complete." -ForegroundColor Yellow
                Write-Host "Open MSYS2 UCRT64, run pacman -Syu, then retry."
            }

        }

    }
    else {

        Write-Host "GNU Make detected." -ForegroundColor Green
        Write-Host "G++ detected." -ForegroundColor Green

    }

}
else {

    Write-Host "Cannot check GNU Make or G++ because MSYS2 is unavailable." -ForegroundColor Yellow

}

# ============================================================
# 9. CONFIGURE USER PATH
# ============================================================

Write-Section "9. Configuring User PATH"

$MsysUsrBin = Join-Path $MsysRoot "usr\bin"
$MsysUcrtBin = Join-Path $MsysRoot "ucrt64\bin"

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

$VerilatorPath = Get-VerilatorPath
$GtkWavePath = Get-GtkWavePath

if ($VerilatorPath) {
    $Results += [PSCustomObject]@{
        Tool = "Verilator"
        Status = "FOUND"
        Path = $VerilatorPath
    }
}
else {
    $Results += [PSCustomObject]@{
        Tool = "Verilator"
        Status = "MISSING"
        Path = "Install OSS CAD Suite"
    }
}

if ($GtkWavePath) {
    $Results += [PSCustomObject]@{
        Tool = "GTKWave"
        Status = "FOUND"
        Path = $GtkWavePath
    }
}
else {
    $Results += [PSCustomObject]@{
        Tool = "GTKWave"
        Status = "MISSING"
        Path = "Install OSS CAD Suite"
    }
}

$MakePath = $null

if (Test-Path -LiteralPath $MsysMake -PathType Leaf) {
    $MakePath = $MsysMake
}
elseif (Test-Command "make") {
    $MakePath = (Get-Command "make").Source
}

if ($MakePath) {
    $Results += [PSCustomObject]@{
        Tool = "GNU Make"
        Status = "FOUND"
        Path = $MakePath
    }
}
else {
    $Results += [PSCustomObject]@{
        Tool = "GNU Make"
        Status = "MISSING"
        Path = "Install through MSYS2"
    }
}

$GppPath = $null

if (Test-Path -LiteralPath $UcrtGpp -PathType Leaf) {
    $GppPath = $UcrtGpp
}
elseif (Test-Command "g++") {
    $GppPath = (Get-Command "g++").Source
}

if ($GppPath) {
    $Results += [PSCustomObject]@{
        Tool = "G++"
        Status = "FOUND"
        Path = $GppPath
    }
}
else {
    $Results += [PSCustomObject]@{
        Tool = "G++"
        Status = "MISSING"
        Path = "Install MSYS2 UCRT64 GCC"
    }
}

if (Test-Command "git") {
    $Results += [PSCustomObject]@{
        Tool = "Git"
        Status = "FOUND"
        Path = (Get-Command "git").Source
    }
}
else {
    $Results += [PSCustomObject]@{
        Tool = "Git"
        Status = "OPTIONAL / MISSING"
        Path = "Install Git for version control"
    }
}

# VS Code Extension Verification

$VSCodeCliPath = Get-VSCodeCliPath

if ($VSCodeCliPath) {

    $InstalledExtensions = @(
        & $VSCodeCliPath --list-extensions 2>$null
    )

    if ($LASTEXITCODE -eq 0) {

        if ($InstalledExtensions -contains "mshr-h.VerilogHDL") {

            $Results += [PSCustomObject]@{
                Tool = "SystemVerilog VS Code Extension"
                Status = "FOUND"
                Path = $VSCodeCliPath
            }

        }
        else {

            $Results += [PSCustomObject]@{
                Tool = "SystemVerilog VS Code Extension"
                Status = "MISSING"
                Path = "Install mshr-h.VerilogHDL"
            }

        }

    }
    else {

        $Results += [PSCustomObject]@{
            Tool = "SystemVerilog VS Code Extension"
            Status = "UNVERIFIED"
            Path = "Unable to list extensions"
        }

    }

}
else {

    $Results += [PSCustomObject]@{
        Tool = "SystemVerilog VS Code Extension"
        Status = "UNVERIFIED"
        Path = "VS Code CLI unavailable"
    }

}

$Results | Format-Table -AutoSize

$MissingRequired = @(
    $Results | Where-Object {
        $_.Tool -in @("Verilator", "GTKWave", "GNU Make", "G++") -and
        $_.Status -eq "MISSING"
    }
)

Write-Host ""

if ($MissingRequired.Count -eq 0) {

    Write-Host "All required build tools appear to be installed." -ForegroundColor Green

}
else {

    Write-Host "Some required tools are missing. Review the verification table." -ForegroundColor Yellow

}

Write-Host ""
Write-Host "Prerequisite setup check completed." -ForegroundColor Cyan
Write-Host "No existing software was uninstalled."
Write-Host "Refer to INSTALLATION.md for additional configuration instructions."

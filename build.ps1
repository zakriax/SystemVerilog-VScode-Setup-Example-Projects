param(
    [Parameter(Mandatory = $true)]
    [string]$TopModule,

    [Parameter(Mandatory = $true)]
    [string[]]$SourceFiles
)

$ErrorActionPreference = "Stop"

# ==================================================
# CONFIGURATION
# ==================================================

$ProjectDir = $PSScriptRoot

# Identify the directory containing the testbench source file.
$TestbenchFile = Join-Path $ProjectDir $SourceFiles[-1]
$TestbenchDir = Split-Path -Parent $TestbenchFile

# Keep generated build and waveform files beside the testbench.
$BuildDir = Join-Path $TestbenchDir "obj_dir_$TopModule"
$VCDFile = Join-Path $TestbenchDir "$TopModule.vcd"
$GTKWaveSaveFile = Join-Path $TestbenchDir "$TopModule.gtkw"

$Verilator = "C:\Program Files\oss-cad-suite\bin\verilator_bin.exe"
$Make = "C:\msys64\usr\bin\make.exe"
$GTKWave = "C:\Program Files\oss-cad-suite\bin\gtkwave.exe"

$Makefile = "V$TopModule.mk"
$Executable = "V$TopModule.exe"

# Keep waveform files beside the testbench (last source file argument).
$TestbenchDir = Split-Path -Parent (Join-Path $ProjectDir $SourceFiles[-1])
$VCDFile = Join-Path $TestbenchDir "$TopModule.vcd"
$GTKWaveSaveFile = Join-Path $TestbenchDir "$TopModule.gtkw"

$env:VERILATOR_ROOT = "C:\PROGRA~1\oss-cad-suite\share\verilator"
$env:PATH = "C:\msys64\ucrt64\bin;C:\msys64\usr\bin;C:\Program Files\oss-cad-suite\bin;C:\Program Files\oss-cad-suite\lib;" + $env:PATH

# ==================================================
# DISPLAY FUNCTIONS
# ==================================================

function Write-Header {
    param([string]$Message)

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor DarkCyan
    Write-Host "  $Message" -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor DarkCyan
}

function Write-Step {
    param([int]$Number, [string]$Message)

    Write-Host ""
    Write-Host "[$Number/5] $Message" -ForegroundColor Cyan
    Write-Host "--------------------------------------------------" -ForegroundColor DarkGray
}

function Write-Success {
    param([string]$Message)

    Write-Host "  [OK] $Message" -ForegroundColor Green
}

function Stop-Build {
    param([string]$Message)

    Write-Host ""
    Write-Host "  [FAILED] $Message" -ForegroundColor Red
    Write-Host ""
    exit 1
}

# ==================================================
# BUILD INFORMATION
# ==================================================

Write-Header "VERILATOR BUILD SYSTEM"

Write-Host "  Top module  : " -NoNewline
Write-Host $TopModule -ForegroundColor Yellow

Write-Host "  Build folder: " -NoNewline
Write-Host $BuildDir -ForegroundColor Gray

Write-Host "  Source files:" -ForegroundColor Gray

foreach ($File in $SourceFiles) {
    Write-Host "    - $File" -ForegroundColor Gray
}

# ==================================================
# VALIDATION
# ==================================================

if (!(Test-Path $Verilator)) {
    Stop-Build "Verilator executable not found: $Verilator"
}

if (!(Test-Path $Make)) {
    Stop-Build "MSYS2 Make executable not found: $Make"
}

if (!(Test-Path $GTKWave)) {
    $GTKWaveCommand = Get-Command gtkwave.exe -ErrorAction SilentlyContinue

    if ($GTKWaveCommand) {
        $GTKWave = $GTKWaveCommand.Source
    }
    else {
        Stop-Build "GTKWave executable not found."
    }
}

foreach ($File in $SourceFiles) {
    if (!(Test-Path (Join-Path $ProjectDir $File))) {
        Stop-Build "Source file not found: $File"
    }
}

Write-Success "Toolchain and source files validated."

# ==================================================
# STEP 1: VERILATOR GENERATION
# ==================================================

Write-Step 1 "Generating C++ and Makefiles"

Push-Location $ProjectDir

try {
    & $Verilator --cc --main --exe --timing --trace -Wall -Wno-DECLFILENAME --top-module $TopModule --Mdir $BuildDir $SourceFiles

    if ($LASTEXITCODE -ne 0) {
        Stop-Build "Verilator generation failed."
    }
}
finally {
    Pop-Location
}

Write-Success "Verilator generation completed."

# ==================================================
# STEP 2: REBUILD VERILATOR RUNTIME
# Suppress GCC warnings with -w
# ==================================================

Write-Step 2 "Building Verilator runtime"

Push-Location $BuildDir

try {
    & $Make -s -B -f $Makefile verilated.o "OPT_GLOBAL=-O2 -w"

    if ($LASTEXITCODE -ne 0) {
        Stop-Build "Verilator runtime compilation failed."
    }

    Write-Success "Verilator runtime compiled."

    # ==================================================
    # STEP 3: BUILD AND LINK
    # Suppress GCC warnings with -w
    # ==================================================

    Write-Step 3 "Compiling and linking simulation"

    & $Make -s -f $Makefile "OPT_GLOBAL=-O2 -w" "OPT_FAST=-Os -w"

    if ($LASTEXITCODE -ne 0) {
        Stop-Build "Simulation compilation or linking failed."
    }
}
finally {
    Pop-Location
}

$ExecutablePath = Join-Path $BuildDir $Executable

if (!(Test-Path $ExecutablePath)) {
    Stop-Build "Simulation executable was not generated: $ExecutablePath"
}

Write-Success "Simulation executable generated."

# ==================================================
# STEP 4: RUN SIMULATION
# ==================================================

Write-Step 4 "Running simulation"

Write-Host ""

Push-Location $TestbenchDir

try {
    # Remove previous waveform to prevent opening stale data.
    if (Test-Path $VCDFile) {
        Remove-Item -LiteralPath $VCDFile -Force
    }

    & $ExecutablePath

    if ($LASTEXITCODE -ne 0) {
        Stop-Build "Simulation execution failed."
    }
}
finally {
    Pop-Location
}

# ==================================================
# STEP 5: GENERATE GTKWave SAVE FILE AND OPEN VIEWER
# ==================================================

Write-Step 5 "Generating GTKWave waveform and opening viewer"

if (-not (Test-Path -LiteralPath $VCDFile -PathType Leaf)) {
    Stop-Build "VCD waveform file not found: $VCDFile"
}

# Read VCD file.
$VCDLines = Get-Content -LiteralPath $VCDFile

# Initialize parser data.
$ScopeStack = [System.Collections.Generic.List[string]]::new()
$GTKWaveLines = [System.Collections.Generic.List[string]]::new()

$GTKWaveLines.Add("[*] GTKWave Analyzer")
$GTKWaveLines.Add("[dumpfile] `"$( $VCDFile.Replace('\', '/') )`"")
$GTKWaveLines.Add("[timestart] 0")

$TopLevelIdentifiers = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)

$LastScope = $null
$SignalCount = 0
$EndTime = [long]0
$DefinitionsEnded = $false

# --------------------------------------------------
# PASS 1: IDENTIFY TOP-LEVEL TESTBENCH SIGNALS
# --------------------------------------------------

foreach ($Line in $VCDLines) {

    if ($Line -match '^\s*\$scope\s+\S+\s+(\S+)\s+\$end') {
        $ScopeStack.Add($Matches[1])
        continue
    }

    if ($Line -match '^\s*\$upscope\s+\$end') {
        if ($ScopeStack.Count -gt 0) {
            $ScopeStack.RemoveAt($ScopeStack.Count - 1)
        }
        continue
    }

    if ($Line -match '^\s*\$var\s+\S+\s+\d+\s+(\S+)\s+\S+(?:\s+\[[^\]]+\])?\s+\$end') {
        if ($ScopeStack.Count -eq 1 -and $ScopeStack[0] -eq $TopModule) {
            [void]$TopLevelIdentifiers.Add($Matches[1])
        }
        continue
    }

    if ($Line -match '^\s*\$enddefinitions\s+\$end') {
        break
    }
}

if ($TopLevelIdentifiers.Count -eq 0) {
    Stop-Build "No top-level testbench signals were found in the VCD file."
}

# --------------------------------------------------
# PASS 2: GENERATE GTKWave SIGNAL LAYOUT
# --------------------------------------------------

$ScopeStack.Clear()

foreach ($Line in $VCDLines) {

    if (-not $DefinitionsEnded) {

        if ($Line -match '^\s*\$scope\s+\S+\s+(\S+)\s+\$end') {
            $ScopeStack.Add($Matches[1])
            continue
        }

        if ($Line -match '^\s*\$upscope\s+\$end') {
            if ($ScopeStack.Count -gt 0) {
                $ScopeStack.RemoveAt($ScopeStack.Count - 1)
            }
            continue
        }

        if ($Line -match '^\s*\$var\s+\S+\s+\d+\s+(\S+)\s+(\S+)(?:\s+(\[[^\]]+\]))?\s+\$end') {

            $IdentifierCode = $Matches[1]
            $Reference = $Matches[2]
            $Range = $Matches[3]

            $Scope = $ScopeStack -join "."
            $FullName = if ($Scope) { "$Scope.$Reference" } else { $Reference }

            if ($Range) {
                $FullName += $Range
            }

            # Keep all top-level signals.
            # Exclude lower-level aliases of top-level signals.
            $IsDuplicate = ($Scope -ne $TopModule) -and $TopLevelIdentifiers.Contains($IdentifierCode)

            if (-not $IsDuplicate) {

                if ($Scope -ne $LastScope) {
                    $GTKWaveLines.Add("@$Scope")
                    $LastScope = $Scope
                }

                $GTKWaveLines.Add($FullName)
                $SignalCount++
            }

            continue
        }

        if ($Line -match '^\s*\$enddefinitions\s+\$end') {
            $DefinitionsEnded = $true
        }
    }
    else {
        if ($Line -match '^\s*#(\d+)') {
            $Timestamp = [long]$Matches[1]

            if ($Timestamp -gt $EndTime) {
                $EndTime = $Timestamp
            }
        }
    }
}

if (-not $DefinitionsEnded) {
    Stop-Build "Invalid VCD file: enddefinitions section was not found."
}

if ($SignalCount -eq 0) {
    Stop-Build "No signals were found in the VCD file."
}

# --------------------------------------------------
# COMPLETE GTKWave SAVE FILE
# --------------------------------------------------

$GTKWaveLines.Insert(3, "[timeend] $EndTime")

Set-Content -LiteralPath $GTKWaveSaveFile -Value $GTKWaveLines -Encoding ASCII

Write-Success "GTKWave save file generated"

Write-Host "  Signals found : $SignalCount"
Write-Host "  VCD time range: 0 - $EndTime"
Write-Host "  Save file     : $GTKWaveSaveFile"

# --------------------------------------------------
# OPEN GTKWave
# --------------------------------------------------

if (-not (Test-Path -LiteralPath $GTKWave -PathType Leaf)) {
    Stop-Build "GTKWave executable not found: $GTKWave"
}

Write-Host ""
Write-Host "  Opening GTKWave..."

& $GTKWave $VCDFile $GTKWaveSaveFile

# ==================================================
# BUILD SUMMARY
# ==================================================

Write-Header "BUILD COMPLETED SUCCESSFULLY"

Write-Host "  Top module  : $TopModule" -ForegroundColor Gray
Write-Host "  Executable  : $Executable" -ForegroundColor Gray
Write-Host "  Build folder: $BuildDir" -ForegroundColor Gray
Write-Host "  Waveform    : $VCDFile" -ForegroundColor Gray

Write-Host ""
Write-Host "  [SUCCESS] Compilation, linking and simulation passed." -ForegroundColor Green
Write-Host ""

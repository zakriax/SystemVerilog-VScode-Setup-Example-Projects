# Installation and Setup Guide

This document explains how to configure the development environment required to build, simulate, and inspect the SystemVerilog projects in this repository.

The instructions are written for **Windows 10/11** using Verilator, GNU Make, G++, GTKWave, Visual Studio Code, and PowerShell.

---

## 1. Prerequisites

The following software is required or recommended for working with this repository:

| Software | Purpose |
|---|---|
| Windows 10/11 | Operating system |
| Visual Studio Code | Source-code editor |
| Verilog-HDL/SystemVerilog Extension | SystemVerilog language support and editor integration |
| OSS CAD Suite | Verilator and GTKWave |
| MSYS2 | GNU Make and G++ |
| Git | Repository cloning and version control |
| PowerShell | Running setup and build scripts |

### 1.1 Automated Prerequisite Setup

This repository includes a PowerShell script named `setup_prerequisites.ps1` to simplify the development environment setup.

The script checks for the following tools:

- Git
- Visual Studio Code
- Verilog-HDL/SystemVerilog VS Code extension (`mshr-h.VerilogHDL`)
- OSS CAD Suite (Verilator and GTKWave)
- MSYS2
- GNU Make
- GNU G++ compiler

If a required tool is missing, the script offers installation options where supported. It also configures the relevant MSYS2 directories in the user's PATH.

The script checks whether the Verilog-HDL/SystemVerilog extension is already installed in Visual Studio Code. If it is missing, the script asks for permission before installing it.

**Running the setup script:**

1. Open PowerShell.
2. Navigate to the repository root directory.
3. Execute the following command:

```powershell
Set-ExecutionPolicy -Scope Process Bypass; .\setup_prerequisites.ps1
```

The script will:

1. Detect existing software installations.
2. Ask for permission before installing missing software.
3. Install supported applications using WinGet.
4. Install GNU Make and G++ through MSYS2 when available.
5. Detect and offer installation of the VS Code SystemVerilog extension.
6. Configure the relevant user PATH entries.
7. Verify the availability of the development tools and SystemVerilog extension.

**Important notes:**

- Existing installations are detected to avoid unnecessary reinstallation.
- The VS Code SystemVerilog extension is installed only after user confirmation.
- Existing extension installations are detected to avoid unnecessary reinstallation.
- The extension is installed through the VS Code command-line interface when available.
- The script does not automatically install OSS CAD Suite. If it is missing, the script guides the user to its official download page.
- Some installations may require administrator privileges.
- Restart PowerShell if newly installed tools are not immediately recognized.
- The script does not build or simulate any SystemVerilog projects.

For manual installation instructions, continue with the following sections.

### 1.2 Visual Studio Code

Download and install Visual Studio Code:

https://code.visualstudio.com/

It is recommended for editing SystemVerilog source files and testbenches.

### 1.3 Git

Download Git for Windows:

https://git-scm.com/downloads/win

Git is required if you want to clone this repository and manage your own changes.

---

## 2. Install OSS CAD Suite

OSS CAD Suite provides the Verilator toolchain and GTKWave waveform viewer.

Download it from:

https://github.com/YosysHQ/oss-cad-suite-build

Follow the installation instructions provided by the project.

For this repository, the expected installation directory is:

```text
C:\Program Files\oss-cad-suite\
```

The important executables are:

```text
C:\Program Files\oss-cad-suite\bin\verilator_bin.exe

C:\Program Files\oss-cad-suite\bin\gtkwave.exe
```

The centralized build script uses these paths for Verilator and GTKWave.

### 2.1 Verify Verilator

Open PowerShell and execute:

```powershell
& "C:\Program Files\oss-cad-suite\bin\verilator_bin.exe" --version
```

A version number should be displayed if Verilator is installed correctly.

### 2.2 Verify GTKWave

Execute:

```powershell
& "C:\Program Files\oss-cad-suite\bin\gtkwave.exe"
```

GTKWave should launch successfully.

---

## 3. Install MSYS2

MSYS2 provides the GNU development tools required by the build system.

Download MSYS2:

https://www.msys2.org/

Install it using the default directory:

```text
C:\msys64\
```

After installation, open the **MSYS2 UCRT64** terminal.

Update the package database and installed packages:

```bash
pacman -Syu
```

If instructed to close and reopen the terminal, do so and complete the update.

Install GNU Make and the GCC toolchain:

```bash
pacman -S --needed make mingw-w64-ucrt-x86_64-gcc
```

This installs:

- GNU Make
- G++ compiler
- GCC toolchain and supporting utilities

### 3.1 Expected Executable Locations

The expected paths are:

```text
C:\msys64\usr\bin\make.exe

C:\msys64\ucrt64\bin\g++.exe
```

### 3.2 Configure Windows PATH

Add these directories to your Windows PATH environment variable:

```text
C:\msys64\usr\bin

C:\msys64\ucrt64\bin
```

Restart PowerShell after updating PATH.

### 3.3 Verify GNU Make

```powershell
make --version
```

### 3.4 Verify G++

```powershell
g++ --version
```

Both commands should display their installed versions.

---

## 4. Verify the Complete Toolchain

Open a new PowerShell terminal and execute:

```powershell
where.exe make
where.exe g++
```

Check Verilator:

```powershell
& "C:\Program Files\oss-cad-suite\bin\verilator_bin.exe" --version
```

Check GTKWave:

```powershell
Test-Path "C:\Program Files\oss-cad-suite\bin\gtkwave.exe"
```

Expected result:

```text
True
```

Your development environment should now have the required tools.

---

## 5. Obtain the Repository

Clone the repository using Git:

```powershell
git clone https://github.com/zakriax/SystemVerilog-VScode-Setup-Example-Projects.git
```

Navigate into the cloned repository:

```powershell
cd SystemVerilog-VScode-Setup-Example-Projects
```

Alternatively, download the repository as a ZIP file from GitHub and extract it.

The repository should contain:

```text
<project-root>/
│
├── assets/
│   └── project-banner.png
│
├── .gitignore
├── README.md
├── INSTALLATION.md
├── LICENSE
├── build.ps1
├── setup_prerequisites.ps1
│
├── 01_Logic_Gates/
├── 02_MUX_2x1/
├── 03_Encoder/
├── 04_Decoder/
├── 05_Half_Adder/
├── 06_Full_Adder/
├── 07_UART_TX/
├── 08_UART_RX/
├── 09_SPI_TX/
├── 10_SPI_RX/
├── 11_UART_FULL_DUPLEX/
└── 12_SPI_FULL_DUPLEX/
```

---

## 6. Configure PowerShell

The build system uses a centralized PowerShell script named `build.ps1`.

If Windows blocks script execution because of the current PowerShell execution policy, you can allow scripts for the current terminal session:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

This change applies only to the current PowerShell process.

Navigate to the repository root:

```powershell
cd <project-root>
```

Alternatively, use the actual directory name if you cloned the repository using its default name.

**Important:** Always run the build script from the repository root, not from an individual project directory.

---

## 7. Build Command Syntax

All projects use the same centralized build script.

The general command format is:

```powershell
.\build.ps1 -TopModule <testbench_top_module> -SourceFiles <design_source_path>,<testbench_source_path>
```

For example:

```powershell
.\build.ps1 -TopModule logic_gates_tb -SourceFiles 01_Logic_Gates\logic_gates.sv,01_Logic_Gates\logic_gates_tb.sv
```

Important:

- Run the command from the repository root.
- Source-file paths are relative to the repository root.
- Specify the testbench top-module name using `-TopModule`.
- Provide the testbench source file last in `-SourceFiles`.

For the build commands of all twelve projects, refer to the [README](README.md).

---

## 8. Run Your First Simulation

Start with the Logic Gates project.

Open PowerShell in the repository root:

```powershell
cd <project-root>
```

Execute:

```powershell
.\build.ps1 -TopModule logic_gates_tb -SourceFiles 01_Logic_Gates\logic_gates.sv,01_Logic_Gates\logic_gates_tb.sv
```

The build script performs the following operations:

1. Validates the provided source files.
2. Generates C++ code using Verilator.
3. Compiles the generated C++ code.
4. Generates the simulation executable.
5. Runs the testbench.
6. Generates a VCD waveform file.
7. Generates a GTKWave save file and supports waveform viewing.

If the simulation completes successfully, the testbench output should indicate that the simulation passed.

---

## 9. Simulation Waveform Analysis

The build system generates waveform files for simulation analysis.

Typical output files include:

```text
obj_dir_<top_module>/
    Simulation executable
    Generated C++ files
    Object files
    Other build artifacts

<testbench_name>.vcd
<testbench_name>.gtkw
```

The generated VCD file contains simulation signal transitions.

Open the waveform using GTKWave to inspect:

- Clock signals
- Reset behavior
- FSM state transitions
- Data transmission and reception
- Control signals
- Timing relationships

The `.gtkw` file stores the GTKWave viewing configuration.

---

## 10. Troubleshooting

### Verilator executable not found

Verify that this file exists:

```text
C:\Program Files\oss-cad-suite\bin\verilator_bin.exe
```

If OSS CAD Suite is installed in a different location, the paths configured in `build.ps1` may need to be updated.

### GNU Make not recognized

Verify that the following directory is included in Windows PATH:

```text
C:\msys64\usr\bin
```

Restart PowerShell after changing PATH.

### G++ not recognized

Verify that the following directory is included in Windows PATH:

```text
C:\msys64\ucrt64\bin
```

Restart PowerShell and check:

```powershell
g++ --version
```

### GTKWave does not launch

Verify that the following executable exists:

```text
C:\Program Files\oss-cad-suite\bin\gtkwave.exe
```

Check the GTKWave executable path configured in `build.ps1` if your installation directory differs.

### PowerShell blocks the build script

For the current terminal session, execute:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Then retry the build command.

### Simulation fails

Check the following:

- The design source file exists.
- The testbench source file exists.
- The top-module name matches the testbench module.
- The design and testbench are provided in the correct order.
- The simulation output contains no failed assertions.

---

## 11. Development Workflow

The recommended workflow for each project is:

1. Open the project directory in Visual Studio Code.
2. Review or modify the SystemVerilog design.
3. Review or modify the corresponding testbench.
4. Open PowerShell in the repository root.
5. Execute the appropriate centralized build command.
6. Inspect simulation results.
7. Open the VCD waveform in GTKWave.
8. Debug and improve the design as necessary.

---

## 12. Additional Documentation

For more information about the projects and their implementation, refer to:

- [Project Overview and Build Commands](README.md)
- [License Information](LICENSE)

---

## Author

**Syed Zakria Ibrahim**  
*Software Engineer | Embedded Systems & Digital Design*

**Experience**  
*3+ Years of Professional Engineering Experience*

**Technical Expertise**  
*Embedded Software & Firmware Development | System-on-Chip (SoC) Design | Linux Kernel & Device Drivers | FPGA & RTL Design | Networking | Hardware–Software Integration*

**Education**  
*B.Sc. in Electrical Engineering, University of Engineering and Technology (UET), Lahore - 2023*

**GitHub:** [zakriax](https://github.com/zakriax)  
**LinkedIn:** [Syed Zakria Ibrahim](https://www.linkedin.com/in/syed-zakria-ibrahim-b36b42195/)  
**Email:** [zakria.ibrahim.official@gmail.com](mailto:zakria.ibrahim.official@gmail.com)

---
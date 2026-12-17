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
| MSYS2 | GNU Make, G++, and AWK |
| Git | Repository cloning and version control |
| PowerShell | Running the prerequisite setup script |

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
- AWK

If a required tool is missing, the script offers installation options where supported. It also configures the relevant MSYS2 and OSS CAD Suite directories in the user's PATH.

The script checks whether the Verilog-HDL/SystemVerilog extension is already installed in Visual Studio Code. If it is missing, the script asks for permission before installing it.

**Running the setup script:**

1. Open PowerShell.
2. Navigate to the repository root directory.
3. Execute the following commands:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\setup_prerequisites.ps1
```

The script will:

1. Detect existing software installations.
2. Ask for permission before installing missing software.
3. Install supported applications using WinGet.
4. Attempt to install GNU Make, G++, and AWK through MSYS2 when installation is required and supported.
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
- Open a new PowerShell window if newly configured PATH entries are not immediately recognized.
- The script prepares the development environment; the Makefile handles project builds and simulations.
- The script does not uninstall existing software.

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

The Makefile uses the OSS CAD Suite installation directory to locate Verilator and GTKWave.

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

You can close the application after confirming that it opens correctly.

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

### 3.1 Update MSYS2

Update the package database and installed packages:

```bash
pacman -Syu
```

If MSYS2 instructs you to close the terminal, close it and reopen the MSYS2 UCRT64 terminal. Run the update command again and repeat this process if necessary until the update completes and MSYS2 reports that the system is up to date.

### 3.2 Install Required Packages

Install GNU Make, AWK, and the GCC toolchain:

```bash
pacman -S --needed make gawk mingw-w64-ucrt-x86_64-gcc
```

This installs:

- GNU Make
- GNU AWK
- G++ compiler
- GCC toolchain and supporting utilities

AWK is required by the Makefile for GTKWave save-file generation.

### 3.3 Expected Executable Locations

The expected paths are:

```text
C:\msys64\usr\bin\make.exe

C:\msys64\usr\bin\awk.exe

C:\msys64\ucrt64\bin\g++.exe
```

### 3.4 Configure Windows PATH

The following directories should be included in your Windows PATH environment variable:

```text
C:\msys64\usr\bin

C:\msys64\ucrt64\bin
```

The OSS CAD Suite binary directory should also be available:

```text
C:\Program Files\oss-cad-suite\bin
```

The automated prerequisite setup script can configure these PATH entries.

Restart PowerShell after updating PATH.

### 3.5 Verify GNU Make

```powershell
make --version
```

### 3.6 Verify G++

```powershell
g++ --version
```

### 3.7 Verify AWK

```powershell
awk --version
```

These commands should display their installed versions.

---

## 4. Verify the Complete Toolchain

Open a new PowerShell terminal and execute:

```powershell
where.exe make
where.exe g++
where.exe awk
where.exe verilator_bin
where.exe gtkwave
```

These commands display the executable locations found through Windows PATH.

**Important:**

If multiple installations of GNU Make or G++ are present, Windows may select the first matching executable in PATH.

For this project, the intended MSYS2 executables are:

```text
C:\msys64\usr\bin\make.exe

C:\msys64\ucrt64\bin\g++.exe
```

Make sure the Makefile uses the intended MSYS2 toolchain paths. The project Makefile is configured to use the expected installation directories by default.

Check Verilator:

```powershell
& "C:\Program Files\oss-cad-suite\bin\verilator_bin.exe" --version
```

Check GTKWave executable availability:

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
├── Makefile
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

## 6. Configure the Build Environment

The repository uses a centralized GNU Make build system.

The Makefile is located in the repository root:

```text
<project-root>/Makefile
```

Open PowerShell and navigate to the repository root:

```powershell
cd "C:\path\to\SystemVerilog-VScode-Setup-Example-Projects"
```

Replace the example path with the actual location of your cloned repository.

The Makefile uses the following default tool locations:

```makefile
OSS_CAD_ROOT ?= C:/PROGRA~1/oss-cad-suite
MSYS_ROOT    ?= C:/msys64
```

These defaults correspond to the expected OSS CAD Suite and MSYS2 installation directories.

If your tools are installed in different locations, you can override these variables when invoking Make.

For example:

```powershell
make OSS_CAD_ROOT="D:/Tools/oss-cad-suite" MSYS_ROOT="D:/Tools/msys64" TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

Use the actual installation paths on your system.

**Important:**

- Run Make from the repository root.
- Do not run build commands from individual project directories.
- Make sure the required tools are available through PATH or the Makefile's configured tool locations.

---

## 7. Build Command Syntax

All projects use the same centralized Makefile.

The general command format is:

```powershell
make TOP=<testbench_top_module> SRCS="<design_source_path> <testbench_source_path>"
```

For example:

```powershell
make TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

**Important:**

- Run the command from the repository root.
- Source-file paths are relative to the folder containing the Makefile.
- Specify the testbench top-module name using `TOP`.
- Provide all required design source files in `SRCS`.
- The last file in `SRCS` must be the testbench.
- Separate source-file paths with spaces.

### 7.1 Available Make Targets

| Target | Description |
|---|---|
| `all` | Builds, runs simulation, generates the GTKWave save file, and opens GTKWave. |
| `build` | Generates Verilator C++ code and compiles the simulation executable. |
| `run` | Builds and runs the simulation. |
| `gtkw` | Runs simulation and generates the GTKWave save file without opening the viewer. |
| `wave` | Same as `all`; opens GTKWave after simulation. |
| `clean` | Removes the current project's build directory and waveform files. |
| `help` | Displays Makefile usage information. |

The default target is `all`.

To display the available usage information:

```powershell
make help
```

### 7.2 Cleaning a Project

The clean target removes the build directory, VCD waveform, GTKWave save file, and temporary GTKWave save file associated with the selected top module.

For example:

```powershell
make clean TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

The `TOP` and `SRCS` arguments are still required when invoking `clean`.

---

## 8. Run Your First Simulation

Start with the Logic Gates project.

Open PowerShell in the repository root:

```powershell
cd "<project-root>"
```

Execute:

```powershell
make TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

The default `all` target performs the following operations:

1. Validates the provided source files.
2. Generates C++ code using Verilator.
3. Compiles the Verilator runtime.
4. Compiles and links the simulation executable.
5. Runs the testbench.
6. Generates a VCD waveform file.
7. Generates a GTKWave save file.
8. Opens GTKWave with automatic Zoom Fit.

If the simulation completes successfully, the testbench output should indicate that the simulation passed.

### 8.1 Build Without Running Simulation

To generate and compile the simulation executable without executing the testbench:

```powershell
make build TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

### 8.2 Run Simulation Without Opening GTKWave

To build and execute the simulation without generating the GTKWave save file or opening the viewer:

```powershell
make run TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

### 8.3 Generate GTKWave Save File Without Opening the Viewer

To run the simulation and generate the GTKWave save file without launching the viewer:

```powershell
make gtkw TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

For the build commands of all twelve projects, refer to the [README](README.md).

---

## 9. Simulation Waveform Analysis

The simulation testbench generates VCD waveform data during execution. The Makefile subsequently generates a GTKWave save file based on the simulation waveform.

The build directory and waveform files are placed in the directory containing the testbench source file.

Typical output files include:

```text
<project-folder>/
│
├── obj_dir_<top_module>/
│   ├── V<top_module>.exe
│   ├── Generated C++ files
│   ├── Object files
│   └── Other build artifacts
│
├── <top_module>.vcd
└── <top_module>.gtkw
```

The generated VCD file contains simulation signal transitions.

Open the waveform using GTKWave to inspect:

- Clock signals.
- Reset behavior.
- FSM state transitions.
- Data transmission and reception.
- Control signals.
- Timing relationships.

The `.gtkw` file stores the GTKWave viewing configuration generated from the simulation waveform.

The default `make` command automatically launches GTKWave after successful simulation and save-file generation.

---

## 10. Troubleshooting

### Verilator executable not found

Verify that this file exists:

```text
C:\Program Files\oss-cad-suite\bin\verilator_bin.exe
```

The Makefile uses the `OSS_CAD_ROOT` variable to locate Verilator.

If OSS CAD Suite is installed in a different location, override `OSS_CAD_ROOT` when running Make or update its default value in the Makefile.

### GNU Make not recognized

Verify that the following directory is included in Windows PATH:

```text
C:\msys64\usr\bin
```

Restart PowerShell after changing PATH.

Check:

```powershell
make --version
```

If multiple Make installations are present, check their locations:

```powershell
where.exe make
```

Ensure that the intended MSYS2 Make executable is available.

### G++ not recognized

Verify that the following directory is included in Windows PATH:

```text
C:\msys64\ucrt64\bin
```

Restart PowerShell and check:

```powershell
g++ --version
```

If multiple G++ installations are present, check their locations:

```powershell
where.exe g++
```

Ensure that the intended MSYS2 UCRT64 compiler is available.

### AWK not recognized

Verify that the following executable exists:

```text
C:\msys64\usr\bin\awk.exe
```

Check:

```powershell
awk --version
```

AWK is required by the Makefile to generate the GTKWave save file.

If AWK is missing, open the MSYS2 UCRT64 terminal and install it:

```bash
pacman -S --needed gawk
```

### GTKWave does not launch

Verify that the following executable exists:

```text
C:\Program Files\oss-cad-suite\bin\gtkwave.exe
```

The Makefile uses the `OSS_CAD_ROOT` variable to locate GTKWave.

If your installation directory differs, override `OSS_CAD_ROOT` or update its default value in the Makefile.

### Source file not found

Check the following:

- The design source file exists.
- The testbench source file exists.
- Source paths are relative to the repository root.
- The source-file paths are separated by spaces.
- All required design dependencies are included in `SRCS`.

### TOP or SRCS is not set

The Makefile requires both `TOP` and `SRCS` for build-related targets.

Use the following command structure:

```powershell
make TOP=<testbench_top_module> SRCS="<source_files>"
```

The `help` target can be executed without these arguments:

```powershell
make help
```

### Simulation fails

Check the following:

- The design source file exists.
- The testbench source file exists.
- The top-module name matches the testbench module.
- All required design dependencies are included.
- The testbench is the last source file in `SRCS`.
- The simulation output contains no failed assertions.

---

## 11. Development Workflow

The recommended workflow for each project is:

1. Open the project directory in Visual Studio Code.
2. Review or modify the SystemVerilog design.
3. Review or modify the corresponding testbench.
4. Open PowerShell in the repository root.
5. Execute the appropriate Make command.
6. Inspect simulation results.
7. Open the VCD waveform in GTKWave.
8. Debug and improve the design as necessary.
9. Use the `clean` target when you want to remove the generated build artifacts.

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
*Embedded Systems | Firmware Development | System-on-Chip (SoC) Architecture & Design | Linux Kernel & Device Driver Development | FPGA & RTL Design | Computer Networking | Hardware–Software Co-Design & Integration*

**Education**  
*B.Sc. in Electrical Engineering, University of Engineering and Technology (UET), Lahore - 2023*

**GitHub:** [zakriax](https://github.com/zakriax)  
**LinkedIn:** [Syed Zakria Ibrahim](https://www.linkedin.com/in/syed-zakria-ibrahim-b36b42195/)  
**Email:** [zakria.ibrahim.official@gmail.com](mailto:zakria.ibrahim.official@gmail.com)

---
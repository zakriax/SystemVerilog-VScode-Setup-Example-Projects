 <p align="center">
  <img src="assets/project-banner.png" alt="SystemVerilog Development Environment & RTL Projects" width="100%">
</p>

# SystemVerilog Learning Projects

A practical collection of digital design and RTL development projects using **SystemVerilog**, **Verilator**, **GNU Make**, and **GTKWave**.

This repository documents my journey into digital design and hardware description languages, starting with fundamental combinational logic and progressing to serial communication protocols, including UART and SPI.

The projects are designed to demonstrate RTL design, testbench development, functional simulation, and waveform analysis.

---

## Project Overview

The repository contains 12 projects organized by increasing complexity.

### 1. Digital Logic Fundamentals

| # | Project | Description |
|---|---|---|
| 01 | Logic Gates | Implementation and verification of fundamental logic gates. |
| 02 | 2x1 Multiplexer | Selects one of two inputs using a select signal. |
| 03 | Encoder | Converts an input signal into a binary encoded output. |
| 04 | Decoder | Decodes binary input into corresponding output signals. |
| 05 | Half Adder | Performs binary addition of two single-bit inputs. |
| 06 | Full Adder | Performs binary addition with carry-in and carry-out. |

### 2. Serial Communication Protocols

| # | Project | Description |
|---|---|---|
| 07 | UART Transmitter | Serializes parallel data and transmits it using UART protocol. |
| 08 | UART Receiver | Receives serial UART data and reconstructs parallel data. |
| 09 | SPI Transmitter | Implements SPI master transmission using the project's supported Mode 0 configuration. |
| 10 | SPI Receiver | Implements SPI master reception using the project's supported Mode 0 configuration. |
| 11 | UART Full Duplex | Integrates UART transmitter and receiver for simultaneous communication. |
| 12 | SPI Full Duplex | Integrates SPI transmission and reception for simultaneous data exchange. |

---

## Repository Structure

```text
<project-root>/
│
├── assets/
│   └── project-banner.png
│
├── Makefile
├── README.md
├── INSTALLATION.md
├── LICENSE
├── .gitignore
├── setup_prerequisites.ps1
│
├── 01_Logic_Gates/
│   ├── logic_gates.sv
│   └── logic_gates_tb.sv
│
├── 02_MUX_2x1/
│   ├── mux_2x1.sv
│   └── mux_2x1_tb.sv
│
├── 03_Encoder/
│   ├── encoder.sv
│   └── encoder_tb.sv
│
├── 04_Decoder/
│   ├── decoder.sv
│   └── decoder_tb.sv
│
├── 05_Half_Adder/
│   ├── half_adder.sv
│   └── half_adder_tb.sv
│
├── 06_Full_Adder/
│   ├── full_adder.sv
│   └── full_adder_tb.sv
│
├── 07_UART_TX/
│   ├── uart_tx.sv
│   └── uart_tx_tb.sv
│
├── 08_UART_RX/
│   ├── uart_rx.sv
│   └── uart_rx_tb.sv
│
├── 09_SPI_TX/
│   ├── spi_tx.sv
│   └── spi_tx_tb.sv
│
├── 10_SPI_RX/
│   ├── spi_rx.sv
│   └── spi_rx_tb.sv
│
├── 11_UART_FULL_DUPLEX/
│   ├── uart.sv
│   └── uart_tb.sv
│
└── 12_SPI_FULL_DUPLEX/
    ├── spi.sv
    └── spi_tb.sv
```

---

## Tools and Technologies

| Tool | Purpose |
|---|---|
| SystemVerilog | RTL design and testbench development |
| Verilator | RTL processing, C++ code generation, and simulation |
| GNU Make | Build automation and dependency management |
| MSYS2 | Windows environment providing GNU build utilities |
| G++ | C++ compilation and linking |
| AWK | Text processing during the build process |
| GTKWave | Simulation waveform visualization |
| PowerShell | Automated prerequisite setup |
| Visual Studio Code | Development environment |
| Verilog-HDL/SystemVerilog Extension | SystemVerilog language support and editor integration |

---

## Getting Started

### Automated Environment Setup

This repository includes an automated PowerShell setup script (`setup_prerequisites.ps1`) to configure the required Windows development environment.

The script detects existing installations, offers to install missing development tools, configures the required environment variables, and performs final toolchain verification.

**To get started:**

1. Clone the repository.
2. Open PowerShell.
3. Navigate to the repository root directory.
4. Execute the prerequisite setup script.

**Clone the repository:**

```powershell
git clone https://github.com/zakriax/SystemVerilog-VScode-Setup-Example-Projects.git
cd SystemVerilog-VScode-Setup-Example-Projects
```

**Execute the setup script:**

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\setup_prerequisites.ps1
```

**Automated Setup Features**

The setup script provides the following functionality:

- **Automatic Administrator Elevation:** Checks for Administrator privileges and automatically requests elevation through Windows User Account Control (UAC) when required.
- **Existing Installation Detection:** Detects installed development tools and reuses existing installations wherever possible.
- **Automated Software Installation:** Offers to install missing software using Windows Package Manager (winget) and MSYS2 package management.
- **OSS CAD Suite Installation:** Automatically downloads and extracts OSS CAD Suite (Verilator and GTKWave) when the required tools are unavailable.
- **Download Management:** Downloads the Windows x64 `.tgz` archive into the user's Downloads directory and reuses an existing archive for the same release.
- **Installation Directory:** Extracts OSS CAD Suite into `C:\Program Files\oss-cad-suite`.
- **Archive Retention:** Keeps the downloaded `.tgz` archive in the Downloads directory after installation, allowing it to be reused for subsequent installation attempts.
- **PATH Configuration:** Configures the Windows User PATH with the required OSS CAD Suite and MSYS2 directories.
- **Final Verification:** Checks the availability and operation of the required development tools.

**Administrator Elevation Workflow**

When the script is launched without Administrator privileges:

1. It automatically requests Administrator access through Windows UAC.
2. After approval, setup continues in a separate elevated PowerShell window.
3. Once setup finishes, the elevated window closes automatically.
4. The original PowerShell terminal displays the captured setup output and final results.

**Note:** Administrator approval is required for elevated operations. If UAC permission is denied, the setup process cannot continue.

After setup, open a **new PowerShell terminal** to use the updated PATH entries.

The prerequisite setup script configures the development environment; project compilation and simulation are handled separately by the root Makefile.

For detailed installation instructions, manual setup, configuration steps, and troubleshooting, see [INSTALLATION.md](INSTALLATION.md).

### Development Environment

| Component | Technology |
|---|---|
| Operating System | Windows 10/11 |
| Hardware Description Language | SystemVerilog |
| Simulator | Verilator |
| Waveform Viewer | GTKWave |
| Build System | GNU Make |
| C++ Compiler | GNU G++ |
| Code Editor | Visual Studio Code |

---

## Centralized Build System

All projects use a single **Makefile** located in the repository root.

```text
<project-root>/
└── Makefile
```

There is no need to maintain separate build scripts for individual projects.

The Makefile provides a centralized build workflow that handles:

1. Source-file validation.
2. Verilator C++ code generation.
3. Verilator runtime compilation.
4. Simulation model compilation and linking.
5. Testbench execution.
6. VCD waveform generation through the testbench.
7. GTKWave save-file generation.
8. GTKWave waveform visualization.

### Generic Command Syntax

The Makefile supports the following command syntax:

```powershell
make [TARGET] TOP=<testbench_top_module> SRCS="<design_source_files> <testbench_source_file>"
```

**Available Targets**

| Target | Description |
|---|---|
| `make` or `make all` | Executes the complete workflow: builds, runs the simulation, generates the GTKWave save file, and opens GTKWave. |
| `make build` | Generates and compiles the simulation executable without running the simulation. |
| `make run` | Builds and executes the simulation without generating or opening a GTKWave save file. |
| `make gtkw` | Builds and runs the simulation, then generates the GTKWave save file without opening GTKWave. |
| `make wave` | Runs the complete workflow and opens GTKWave. |
| `make clean` | Removes the project's generated build artifacts and waveform files. |
| `make help` | Displays Makefile usage information and available targets. |

**Notes:**

- If no target is specified, `all` is executed by default.
- `TOP` specifies the testbench top module.
- `SRCS` specifies all required design source files, including dependent modules, followed by the testbench source file.
- All source paths are relative to the repository root.
- Source files must be listed in the correct dependency order, with dependent modules before the top-level design and the testbench listed last.
- The `TOP` and `SRCS` parameters are required for project-specific targets, including `clean`.
- The `help` target does not require project-specific parameters.
- Incremental build is enabled, so up-to-date build stages are skipped automatically.

### Incremental Build Support

The Makefile implements incremental build checks to avoid unnecessary compilation.

When generated files and the simulation executable are already up to date, Make skips the corresponding build stages and proceeds with the remaining workflow.

This reduces build time when working repeatedly on the same project.

**Incremental build behavior:**

- First build: executes all five stages.
- Subsequent build without source changes: skips completed compilation stages and proceeds to simulation and waveform generation.
- Build after relevant source changes: rebuilds the affected generated files and executable as required.
- Clean build: removes generated files before rebuilding.

To perform a fresh build, use the `clean` target before running the normal build command.

**Example:**

```powershell
make clean TOP=uart_tx_tb SRCS="07_UART_TX/uart_tx.sv 07_UART_TX/uart_tx_tb.sv"
```

Then rebuild:

```powershell
make TOP=uart_tx_tb SRCS="07_UART_TX/uart_tx.sv 07_UART_TX/uart_tx_tb.sv"
```

### Build Workflow

The Makefile organizes the complete build and simulation process into five stages.

| Stage | Operation | Description |
|---|---|---|
| [1/5] | Verilator Generation | Generates C++ source files and build Makefiles. |
| [2/5] | Runtime Compilation | Compiles the Verilator runtime. |
| [3/5] | Simulation Compilation | Compiles the generated simulation model and links the executable. |
| [4/5] | Simulation Execution | Runs the testbench and generates simulation output and VCD waveform data. |
| [5/5] | GTKWave Generation | Generates the GTKWave save file and prepares waveform visualization. |

Stages 1–3 may be skipped during incremental builds when their outputs are already up to date.

### Terminal Output

The Makefile provides structured and color-coded terminal output to make the build process easier to follow.

The terminal presentation includes:

- Colored build-system headings.
- Numbered build stages.
- Clear separation between build operations.
- Green success indicators.
- Red failure indicators.
- Informational messages and build summaries.
- Project details, including the top module and build directory.

This makes it easier to identify the current build stage, compilation results, simulation status, and errors.

---

## Build Commands for All Projects

Run these commands from the repository root.

### 01. Logic Gates

```powershell
make TOP=logic_gates_tb SRCS="01_Logic_Gates/logic_gates.sv 01_Logic_Gates/logic_gates_tb.sv"
```

### 02. 2x1 Multiplexer

```powershell
make TOP=mux_2x1_tb SRCS="02_MUX_2x1/mux_2x1.sv 02_MUX_2x1/mux_2x1_tb.sv"
```

### 03. Encoder

```powershell
make TOP=encoder_tb SRCS="03_Encoder/encoder.sv 03_Encoder/encoder_tb.sv"
```

### 04. Decoder

```powershell
make TOP=decoder_tb SRCS="04_Decoder/decoder.sv 04_Decoder/decoder_tb.sv"
```

### 05. Half Adder

```powershell
make TOP=half_adder_tb SRCS="05_Half_Adder/half_adder.sv 05_Half_Adder/half_adder_tb.sv"
```

### 06. Full Adder

```powershell
make TOP=full_adder_tb SRCS="05_Half_Adder/half_adder.sv 06_Full_Adder/full_adder.sv 06_Full_Adder/full_adder_tb.sv"
```

### 07. UART Transmitter

```powershell
make TOP=uart_tx_tb SRCS="07_UART_TX/uart_tx.sv 07_UART_TX/uart_tx_tb.sv"
```

### 08. UART Receiver

```powershell
make TOP=uart_rx_tb SRCS="08_UART_RX/uart_rx.sv 08_UART_RX/uart_rx_tb.sv"
```

### 09. SPI Transmitter

```powershell
make TOP=spi_tx_tb SRCS="09_SPI_TX/spi_tx.sv 09_SPI_TX/spi_tx_tb.sv"
```

### 10. SPI Receiver

```powershell
make TOP=spi_rx_tb SRCS="10_SPI_RX/spi_rx.sv 10_SPI_RX/spi_rx_tb.sv"
```

### 11. UART Full Duplex

```powershell
make TOP=uart_tb SRCS="07_UART_TX/uart_tx.sv 08_UART_RX/uart_rx.sv 11_UART_FULL_DUPLEX/uart.sv 11_UART_FULL_DUPLEX/uart_tb.sv"
```

### 12. SPI Full Duplex

```powershell
make TOP=spi_tb SRCS="09_SPI_TX/spi_tx.sv 10_SPI_RX/spi_rx.sv 12_SPI_FULL_DUPLEX/spi.sv 12_SPI_FULL_DUPLEX/spi_tb.sv"
```

### Help Command

Display Makefile usage information:

```powershell
make help
```

---

## Simulation and Waveform Analysis

Each project includes a dedicated testbench to verify its design functionality.

During simulation, the testbench generates simulation output and writes VCD waveform data when waveform dumping is enabled.

The Makefile generates a GTKWave save file based on the simulation waveform and prepares the waveform viewer for inspection.

Both files are generated in the directory containing the testbench source file.

Typical generated files include:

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

The generated files serve the following purposes:

| File | Purpose |
|---|---|
| `obj_dir_<top_module>/` | Contains Verilator-generated files and compiled simulation artifacts. |
| `V<top_module>.exe` | Simulation executable. |
| `<top_module>.vcd` | Stores signal-value changes recorded during simulation. |
| `<top_module>.gtkw` | Stores GTKWave waveform viewing configuration. |

The VCD waveform can be opened using GTKWave to inspect:

- Clock signals.
- Reset behavior.
- FSM state transitions.
- Data transmission and reception.
- Control signals.
- Timing relationships.

The GTKWave save file organizes the generated signals for convenient waveform inspection.

---

## Learning Objectives

Through these projects, I aim to develop practical skills in:

- Digital logic design.
- Combinational and sequential circuits.
- SystemVerilog RTL coding.
- Parameterized hardware modules.
- Finite State Machine (FSM) design.
- Serial communication protocols.
- UART and SPI architecture.
- Testbench development.
- Functional verification.
- RTL simulation and waveform debugging.
- Automated HDL build workflows.

---

## Project Status

All 12 projects have been implemented, compiled, and successfully simulated using the centralized Makefile build system.

| Project | Status |
|---|---|
| 01 – Logic Gates | Completed |
| 02 – 2x1 Multiplexer | Completed |
| 03 – Encoder | Completed |
| 04 – Decoder | Completed |
| 05 – Half Adder | Completed |
| 06 – Full Adder | Completed |
| 07 – UART TX | Completed |
| 08 – UART RX | Completed |
| 09 – SPI TX | Completed |
| 10 – SPI RX | Completed |
| 11 – UART Full Duplex | Completed |
| 12 – SPI Full Duplex | Completed |

*All projects have passed their respective compilation and simulation tests.*

---

## Support This Project

If you find these SystemVerilog learning projects useful, consider giving the repository a star ⭐ on GitHub.

Your feedback, suggestions, bug reports, and contributions are always welcome. They help support the continued development of this project, improve its documentation, and guide future enhancements.

If you have ideas for new projects, improvements, or additional learning resources, feel free to get in touch.

**Contact:** zakria.ibrahim.official@gmail.com

Your interest, feedback, and support are greatly appreciated!

---

## License

Copyright (c) 2026 Syed Zakria Ibrahim

This project is licensed under the **PolyForm Noncommercial License 1.0.0**.

You are permitted to use, study, modify, and distribute this project for noncommercial purposes, subject to the terms and conditions of the license.

Commercial use is not permitted under this license. Separate permission from the copyright holder is required for commercial use.

See the [LICENSE](LICENSE) file or the [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0) for the complete license terms.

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
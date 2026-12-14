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
| 09 | SPI Transmitter | Implements SPI master transmission with configurable clock polarity and phase. |
| 10 | SPI Receiver | Implements SPI master reception with configurable clock polarity and phase. |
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
├── build.ps1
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
| Verilator | RTL linting, compilation, and simulation |
| GNU Make | Build automation |
| G++ | C++ compilation and linking |
| GTKWave | Simulation waveform visualization |
| PowerShell | Centralized build automation |
| Visual Studio Code | Development environment |
| Verilog-HDL/SystemVerilog Extension | SystemVerilog language support and editor integration |

## Getting Started

### Automated Environment Setup

This repository includes a PowerShell setup script (`setup_prerequisites.ps1`) to simplify the configuration of your Windows development environment.

The script checks for the required development tools, offers to install missing software, and configures relevant environment variables.

**To get started:**

1. Clone the repository and open PowerShell.
2. Navigate to the repository root directory.
3. Execute the following command:

```powershell
Set-ExecutionPolicy -Scope Process Bypass; .\setup_prerequisites.ps1
```

The setup script will check your existing installations, ask for confirmation before installing missing software, and perform a final verification of the development environment.

**Note:** OSS CAD Suite (Verilator and GTKWave) must currently be installed manually if it is not already available. The script will guide you to its official download page.

Once the prerequisites are configured, you can start building and simulating the projects using the centralized `build.ps1` script.

For detailed installation instructions, manual setup, configuration steps, and troubleshooting, see [INSTALLATION.md](INSTALLATION.md).

### Development Environment

| Component | Technology |
|---|---|
| Operating System | Windows 10/11 |
| Hardware Description Language | SystemVerilog |
| Simulator | Verilator |
| Waveform Viewer | GTKWave |
| Build System | PowerShell + GNU Make |
| C++ Compiler | GNU G++ |
| Code Editor | Visual Studio Code |

---

## Centralized Build System

All projects use a single PowerShell build script located in the repository root:

```text
build.ps1
```

There is no need to maintain separate build scripts for individual projects.

The script handles:

1. Source-file validation.
2. Verilator code generation.
3. C++ compilation.
4. Simulation executable generation.
5. Testbench execution.
6. VCD waveform generation.
7. GTKWave save-file generation and waveform viewing.

### Build Command Syntax

Open PowerShell in the repository root directory:

```powershell
cd <project-root>
```

Use the following command structure:

```powershell
.\build.ps1 -TopModule <testbench_top_module> -SourceFiles <design_source_path>,<testbench_source_path>
```

**Important:** Source paths are relative to the repository root. Always provide the testbench source file last.

---

## Build Commands for All Projects

### 01. Logic Gates

```powershell
.\build.ps1 -TopModule logic_gates_tb -SourceFiles 01_Logic_Gates\logic_gates.sv,01_Logic_Gates\logic_gates_tb.sv
```

### 02. 2x1 Multiplexer

```powershell
.\build.ps1 -TopModule mux_2x1_tb -SourceFiles 02_MUX_2x1\mux_2x1.sv,02_MUX_2x1\mux_2x1_tb.sv
```

### 03. Encoder

```powershell
.\build.ps1 -TopModule encoder_tb -SourceFiles 03_Encoder\encoder.sv,03_Encoder\encoder_tb.sv
```

### 04. Decoder

```powershell
.\build.ps1 -TopModule decoder_tb -SourceFiles 04_Decoder\decoder.sv,04_Decoder\decoder_tb.sv
```

### 05. Half Adder

```powershell
.\build.ps1 -TopModule half_adder_tb -SourceFiles 05_Half_Adder\half_adder.sv,05_Half_Adder\half_adder_tb.sv
```

### 06. Full Adder

```powershell
.\build.ps1 -TopModule full_adder_tb -SourceFiles 06_Full_Adder\full_adder.sv,06_Full_Adder\full_adder_tb.sv
```

### 07. UART Transmitter

```powershell
.\build.ps1 -TopModule uart_tx_tb -SourceFiles 07_UART_TX\uart_tx.sv,07_UART_TX\uart_tx_tb.sv
```

### 08. UART Receiver

```powershell
.\build.ps1 -TopModule uart_rx_tb -SourceFiles 08_UART_RX\uart_rx.sv,08_UART_RX\uart_rx_tb.sv
```

### 09. SPI Transmitter

```powershell
.\build.ps1 -TopModule spi_tx_tb -SourceFiles 09_SPI_TX\spi_tx.sv,09_SPI_TX\spi_tx_tb.sv
```

### 10. SPI Receiver

```powershell
.\build.ps1 -TopModule spi_rx_tb -SourceFiles 10_SPI_RX\spi_rx.sv,10_SPI_RX\spi_rx_tb.sv
```

### 11. UART Full Duplex

```powershell
.\build.ps1 -TopModule uart_tb -SourceFiles 11_UART_FULL_DUPLEX\uart.sv,11_UART_FULL_DUPLEX\uart_tb.sv
```

### 12. SPI Full Duplex

```powershell
.\build.ps1 -TopModule spi_tb -SourceFiles 12_SPI_FULL_DUPLEX\spi.sv,12_SPI_FULL_DUPLEX\spi_tb.sv
```

---

## Simulation and Waveform Analysis

Each project includes a dedicated testbench to verify its design functionality.

The centralized build script generates simulation output and waveform files.

Typical generated files include:

```text
obj_dir_<top_module>/
    Simulation executable
    Generated C++ files
    Object files
    Build artifacts

<testbench_name>.vcd
<testbench_name>.gtkw
```

The VCD waveform can be opened using GTKWave to inspect:

- Clock signals
- Reset behavior
- FSM state transitions
- Data transmission and reception
- Control signals
- Timing relationships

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
| 11 – UART Full Duplex | Simulation developed |
| 12 – SPI Full Duplex | Mode 0 loopback simulation passed |

*Project status reflects the current development and verification stage.*

---

## Support This Project

If you find these SystemVerilog learning projects useful and would like to support their continued development, documentation, and future improvements, I'd be happy to hear from you.

I'm currently exploring community support for this project. If you're interested in contributing financially, please feel free to contact me.

**Contact:** zakria.ibrahim.official@gmail.com

Your interest and support are greatly appreciated!

---

## License

Copyright (c) 2026 Syed Zakria Ibrahim

This project is licensed under the PolyForm Noncommercial License 1.0.0.

You are permitted to use, study, modify, and share this project for
noncommercial purposes, subject to the license terms.

Commercial use is not permitted without prior written permission
from the copyright holder.

See the [LICENSE](LICENSE) file for the complete license terms.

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

# Synchronous FIFO Design and Verification

A parameterized synchronous First-In First-Out (FIFO) buffer designed using SystemVerilog and verified using Verilator. The project covers RTL design, functional verification, waveform analysis, and FPGA-oriented synthesis using Yosys.

## Project Overview

The FIFO stores data in the order it is written and outputs it in the same order when read. It uses circular read and write pointers to manage the buffer.

**Design Parameters**
- Data Width: 8 bits
- FIFO Depth: 16 entries
- Architecture: Synchronous FIFO
- Read and Write: Independent enable signals

## Features

- Parameterized FIFO architecture
- Full and empty flag generation
- Circular read and write pointers
- FIFO occupancy counter
- Simultaneous read and write support
- Handling of full and empty boundary conditions
- Registered data output

## Verification

A SystemVerilog testbench was developed to verify the FIFO functionality.

**Verification includes:**
- Directed testing
- Randomized testing
- Full and empty condition checks
- Pointer wraparound verification
- Simultaneous read/write operations
- Data ordering checks
- Assertions and functional coverage tracking

**Simulation result:** All FIFO tests passed.

## Tools Used

| Tool | Purpose |
|---|---|
| SystemVerilog | RTL design and testbench |
| Verilator | Simulation and linting |
| GTKWave | Waveform analysis |
| Yosys | Logic synthesis |
| Graphviz | Schematic visualization |

## Synthesis Results

The design was synthesized using Yosys for a Xilinx 7-Series FPGA target.

**Target device:** Artix-7 XC7A35T (Basys 3)

| Resource | Synthesized count |
|---|---:|
| LUT primitives | 23 |
| FDRE flip-flops | 21 |
| RAM32M distributed RAM | 2 |
| Estimated logic cells | 19 |

*These are synthesis estimates, not post-place-and-route utilization or timing results.*

Detailed reports are available in:
- `synthesis_report.txt`
- `artix7_synthesis_report.txt`

## Project Structure

```text
Synchronous-FIFO-SystemVerilog/
├── fifo.sv
├── fifo_tb.sv
├── fifo.vcd
├── fifo_schematic.dot
├── fifo_schematic.svg
├── synthesis_report.txt
├── artix7_synthesis_report.txt
├── README.md
└── .gitignore
```

## Running the Project

### 1. Lint the RTL

```bash
verilator --lint-only --Wall --top-module fifo fifo.sv
```

### 2. Compile the testbench

```bash
verilator --binary --timing --trace --assert --Wall --top-module fifo_tb fifo.sv fifo_tb.sv
```

### 3. Run simulation

```bash
./obj_dir/Vfifo_tb
```

### 4. View waveforms

```bash
gtkwave fifo.vcd
```

### 5. Run generic synthesis

```bash
yosys -p "read_verilog -sv fifo.sv; hierarchy -top fifo; synth -top fifo; stat"
```

## Author

**Madhav Saiprasad**

Electronics and Communication Engineering

[GitHub Profile](https://github.com/Madhav-3006)

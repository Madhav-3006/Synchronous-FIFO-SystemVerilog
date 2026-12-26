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
| RAM32M distributed RAM

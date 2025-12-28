# Asynchronous FIFO (Async FIFO)

A Verilog implementation of an asynchronous First-In-First-Out (FIFO) buffer designed for clock domain crossing and safe data transfer between different clock domains.

## Overview

This project implements a robust asynchronous FIFO that safely transfers data between two independent clock domains. The design uses gray code conversion and synchronization techniques to ensure data integrity across clock domain boundaries, preventing metastability issues and data corruption.

## Features

- **Dual Clock Domain Support**: Independent read and write clocks
- **Gray Code Conversion**: Binary-to-Gray and Gray-to-Binary converters for safe clock domain crossing
- **Synchronization Modules**: Dedicated synchronizers for read-to-write and write-to-read pointer crossing
- **Empty/Full Flags**: Proper generation of empty and full flags
- **Configurable FIFO Depth**: Parameterizable address width for flexible FIFO sizing
- **Data Width**: 8-bit data path (configurable via parameters)

## Project Structure

```
├── sources_1/
│   ├── new/                     # RTL Source Files
│   │   ├── bin2gray.v          # Binary to Gray Code Converter
│   │   ├── gray2bin.v          # Gray Code to Binary Converter
│   │   ├── fifomem.v           # FIFO Memory (RAM Module)
│   │   ├── rptr_empty.v        # Read Pointer and Empty Flag Generator
│   │   ├── wptr_full.v         # Write Pointer and Full Flag Generator
│   │   ├── sync_r2w.v          # Read-to-Write Domain Synchronizer
│   │   ├── sync_w2r.v          # Write-to-Read Domain Synchronizer
│   │   └── async_fifo_wrapper.v # Top-level wrapper module
│   │
│   └── bd/                      # Xilinx Block Diagram Design
│       └── async_fifo/          # Block diagram and IP cores
│           ├── async_fifo.bd    # Block diagram file
│           ├── async_fifo.bda   # Block diagram automation
│           └── ip/              # IP core instances
│
├── sim_1/new/
│   └── tb_fifo.v               # Testbench for Simulation
│
└── README.md                    # This file
```

## Module Descriptions

### Core Modules

- **bin2gray.v**: Converts binary counters to Gray code for safe cross-domain synchronization
  - Parameter: `ADDRSIZE` - Address/counter width

- **gray2bin.v**: Converts Gray code back to binary for counter reconstruction
  - Parameter: `ADDRSIZE` - Address/counter width

- **fifomem.v**: Dual-port RAM storing FIFO data
  - Parameter: `ADDRSIZE` - Memory depth (2^ADDRSIZE)
  - Parameter: `DATAWIDTH` - Data word width

- **wptr_full.v**: Write pointer management and full flag generation
  - Detects FIFO full condition
  - Increments write pointer on valid writes

- **rptr_empty.v**: Read pointer management and empty flag generation
  - Detects FIFO empty condition
  - Increments read pointer on valid reads

- **sync_w2r.v**: Synchronizer for write pointer crossing to read clock domain
  - Prevents metastability using flip-flop synchronizers

- **sync_r2w.v**: Synchronizer for read pointer crossing to write clock domain
  - Prevents metastability using flip-flop synchronizers

## Simulation

A testbench (`tb_fifo.v`) is provided for functional verification:

```bash
# Run simulation in your Xilinx/simulation environment
vsim -f tb_fifo.v
```

The testbench exercises:
- Basic write and read operations
- Full and empty flag conditions
- Clock domain crossing scenarios
- Reset conditions

### Simulation Waveform

Below is a sample waveform showing the async FIFO in operation, demonstrating proper data transfer, flag generation, and clock domain crossing:

![Async FIFO Simulation Waveform](waveform.png)

The waveform shows:
- **Write clock (clk_0)**: Write domain clock
- **Read clock (rclk_0)**: Read domain clock (different frequency)
- **Write data (wdata_0)**: Data being written to FIFO
- **Write pointer**: Gray-coded write pointer synchronized to read domain
- **Read pointer**: Gray-coded read pointer synchronized to write domain
- **Full flag (wfull_0)**: Asserted when FIFO is full
- **Empty flag (rempty_0)**: Asserted when FIFO is empty
- **Read data (rdata_0)**: Data being read from FIFO

## Design Principles

This implementation follows the industry-standard techniques described in **"Simulation and Synthesis Techniques for Asynchronous FIFO Design"** by Clifford E. Cummings, which provides comprehensive coverage of:

- Metastability prevention using synchronizers
- Gray code for safe multi-bit data crossing
- Proper full/empty flag generation
- Clock domain crossing best practices

## Key Design Considerations

1. **Metastability Handling**: Synchronizers use cascaded flip-flops to synchronize Gray-coded pointers across clock domains
2. **Gray Code Safety**: Single-bit changes in Gray code ensure safe multi-bit crossing
3. **Full/Empty Detection**: Proper handling of wrap-around and comparison logic
4. **Clock Ratio Independence**: Works with any ratio of read and write clock frequencies

## Parameters

Modify the parameters in the top-level module to customize:
- `ADDRSIZE`: FIFO depth (default: 4 → 16 locations)
- `DATAWIDTH`: Data word width (default: 8 bits)

## Synthesis

This design is suitable for:
- FPGA implementation (Xilinx, Altera, etc.)
- ASIC implementation
- Behavioral and gate-level simulation

Compatible tools:
- Xilinx ISE/Vivado
- ModelSim/QuestaSim
- IceCube/Lattice Diamond
- Other standard HDL simulators

## References

- **Clifford E. Cummings**: "Simulation and Synthesis Techniques for Asynchronous FIFO Design"
  - Essential reference for async FIFO design best practices
  - [Available at: www.sunburst-design.com](http://www.sunburst-design.com)

## Usage

To integrate this FIFO into your design:

1. Include the module files in your Xilinx/synthesis project
2. Instantiate `async_fifo_wrapper` or the individual modules
3. Connect your write-domain clock and reset to `clk_0` and `wrst_0`
4. Connect your read-domain clock and reset to `rclk_0` and `rwst_0`
5. Use `wfull_0` flag to gate write operations
6. Use `rempty_0` flag to gate read operations

## License

This implementation is provided as educational material for HDL design and verification.

## Author Notes

Built as part of HFT (High-Frequency Trading) training exercises to understand critical clock domain crossing techniques used in high-performance digital systems.

---

**Disclaimer**: This is an educational implementation. Always verify behavior thoroughly before using in production systems, especially for timing-critical applications.

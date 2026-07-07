# Parameterised Synchronous FIFO Design & Verification

## Project Overview
This repository contains a fully parameterised synchronous FIFO (First-In-First-Out) buffer implemented in Verilog. The design decouples data producers and consumers operating within the same clock domain, dynamically scaling both data bus width and memory depth using Verilog parameters.

## Key Features
- **Scalable Architecture:** Fully parameterised `DATA_WIDTH` and `DEPTH` using `$clog2` for automated pointer sizing.
- **Pointer Wrap-Bit Scheme:** Solves the full/empty ambiguity problem by utilizing an extra MSB bit on pointers to track memory wraparound loops.
- **Advanced Flag Tracking:** Generates real-time occupancy status (`fifo_count`) along with programmable `almost_full` and `almost_empty` thresholds.
- **Defensive Hardware Protection:** Implements overflow and underflow mitigation logic linked to sticky error flags that capture illegal operations until system reset.

## Simulation & Verification Results
The design was functionally verified using a self-checking testbench architecture featuring a software reference model scoreboard. The simulation ran through the following test suite:
1. Active-low synchronous reset integrity check.
2. Single element write-read verification.
3. Back-to-back burst fill to maximum capacity (asserting the `full` flag).
4. Full boundary drainage loop (asserting the `empty` flag).
5. Exception handling verification for illegal underflow and overflow conditions.

### Simulation Waveform Trace
Below is the verified timing execution captured from the simulation run:

![Simulation Waveform](./Screenshot%202026-07-07%20182908.png)

## Repository Structure
- `sysc_fifo.v` : Core Parameterised RTL Hardware Implementation
- `sync_fifo_tb.v` : Self-Checking Testbench Simulation Script
- `README.md` : Project Documentation

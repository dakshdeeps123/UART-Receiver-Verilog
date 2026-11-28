# UART Receiver RTL Design using Verilog

## Overview
This project implements an 8-bit UART (Universal Asynchronous Receiver Transmitter) Receiver using Verilog HDL. The design uses a Finite State Machine (FSM) and 16× oversampling to receive serial data and convert it into parallel data.

The design was simulated using Synopsys VCS and verified using Synopsys Verdi waveform analysis.

## Features
- 8-bit serial data reception
- 16× baud rate oversampling
- FSM-based architecture
- Two-stage synchronizer for asynchronous RX input
- Start bit detection and validation
- Even parity error detection
- Stop bit and framing error detection
- Data valid output indication

## Architecture

The receiver consists of the following functional blocks:

1. **Synchronizer:** Two flip-flops synchronize the asynchronous RX input with the system clock.
2. **Baud Tick Generator:** Generates sampling ticks using the system clock.
3. **FSM Controller:** Controls the reception process through five states:
   - IDLE
   - START
   - DATA
   - PARITY
   - STOP
4. **Shift Register:** Collects incoming serial bits and reconstructs 8-bit parallel data.
5. **Error Detection:** Detects parity and framing errors.

## Design Parameters

| Parameter | Value |
|---|---|
| System Clock | 100 MHz |
| Baud Rate | 9600 bps |
| Oversampling | 16× |
| Data Width | 8 bits |
| Parity | Even |
| FSM States | 5 |

## Tools Used
- Verilog HDL
- Synopsys VCS
- Synopsys Verdi
- Linux

## Simulation

The RTL design was simulated using a Verilog testbench.

The simulation waveform was analyzed using Synopsys Verdi.

**Observed Simulation Result:**
- Received Data: `A5`
  
## Simulation Waveform

The following waveform shows the UART receiver simulation in Synopsys Verdi.

![UART Receiver Waveform](uart.png)

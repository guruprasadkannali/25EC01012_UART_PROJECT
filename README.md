# UART Communication System on Basys 3 FPGA

## Project Overview

This project implements a Universal Asynchronous Receiver-Transmitter
(UART) communication system using Verilog HDL on the **Digilent Basys 3
FPGA development board**.

The system supports serial data transmission and reception, allowing
communication between a computer and the FPGA through a USB-to-UART
interface.

The project includes both a UART transmitter and receiver, with baud
rate generation and synchronization logic.

## Features

-   UART serial data transmission.
-   UART serial data reception.
-   Configurable baud rate generation.
-   8-bit data transmission and reception.
-   LSB-first data transmission.
-   Receiver synchronization using a two-stage synchronizer.
-   16× oversampling for reliable start-bit detection and data sampling.
-   FPGA implementation on the Basys 3 board.
-   PC-to-FPGA and FPGA-to-PC communication using Tera Term.

## Project File Structure

``` text
Basys3_UART/
├── Basys3_UART.xdc
├── baud_rate_generator.v
├── uart_tx.v
├── uart_rx.v
└── uart_loop.v
```

## Module Description

### 1. Baud Rate Generator

-   Generates timing enables required for UART transmission and
    reception.
-   Provides the timing reference for serial communication.
-   Supports the required oversampling clock enable.

### 2. UART Transmitter (`uart_tx.v`)

-   Converts parallel 8-bit data into serial data.
-   Transmits data starting with the start bit.
-   Sends data from LSB to MSB.
-   Generates the stop bit after data transmission.

### 3. UART Receiver (`uart_rx.v`)

-   Receives incoming serial data.
-   Uses two-stage synchronization to reduce metastability risk.
-   Detects and validates the start bit.
-   Uses 16× oversampling for data sampling.
-   Converts received serial data into an 8-bit parallel output.

### 4. UART Top Module (`uart_loop.v`)

-   Integrates the baud rate generator, transmitter and receiver.
-   Connects the individual modules.
-   Provides the interface for data transmission and reception.

### 5. Constraints File (`Basys3_UART.xdc`)

-   Defines FPGA pin assignments.
-   Maps UART signals to the appropriate Basys 3 board pins.
-   Defines the clock constraint.

## UART Communication Format

  Parameter       Configuration
  --------------- ---------------------
  Communication   Asynchronous Serial
  Data Width      8 bits
  Data Order      LSB First
  Start Bit       1 bit
  Stop Bit        1 bit
  Oversampling    16×

## Hardware Requirements

-   Digilent Basys 3 FPGA Development Board
-   Computer/Laptop
-   USB cable
-   Tera Term terminal software

## Software Requirements

-   AMD Xilinx Vivado
-   Verilog HDL
-   Tera Term

## Implementation Workflow

1.  Design the baud rate generator.
2.  Implement the UART transmitter.
3.  Implement the UART receiver.
4.  Integrate all modules using the top module.
5.  Simulate the design using Verilog testbenches.
6.  Assign FPGA pins using the XDC constraints file.
7.  Synthesize and implement the design in Vivado.
8.  Program the Basys 3 FPGA.
9.  Establish serial communication with the computer using Tera Term.

## Applications of UART

-   Serial communication between microcontrollers and computers.
-   FPGA debugging and monitoring.
-   Embedded system communication.
-   Communication between digital hardware modules.
-   Data exchange between electronic devices.

## Learning Outcomes

Through this project, I gained practical experience in:

-   RTL design using Verilog HDL.
-   Finite State Machine (FSM) based design.
-   Serial communication protocols.
-   Clock enable generation and timing control.
-   Synchronization and metastability concepts.
-   FPGA synthesis, implementation and hardware testing.
-   Real-time communication between a PC and FPGA.

## Acknowledgement

The project was developed with reference to UART design concepts and
Verilog implementation techniques studied through All About VLSI
lectures.

**Platform:** Digilent Basys 3 FPGA\
**HDL:** Verilog\
**Development Tool:** AMD Xilinx Vivado

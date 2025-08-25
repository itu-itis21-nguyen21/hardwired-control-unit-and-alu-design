# Hardwired Control Unit and ALU Design for a Custom Architecture

This project involves the design and **Verilog HDL** implementation of a **hardwired control unit** for a custom 16-bit processor architecture, building upon a register-centric design. The goal is to create a functional CPU datapath capable of fetching, decoding, and executing a defined instruction set. The project is divided into several key parts, focusing on individual components that collectively form the processor's core.

## Purpose of the Project

The primary objective of this project is to provide a comprehensive understanding of computer organization principles by:

*   **Hardwired Control Unit Design:** Implementing the logic to generate control signals based on the current instruction opcode and clock cycle, ensuring proper sequencing of operations within the datapath.
*   **Instruction Fetch-Decode-Execute Cycle:** Simulating the fundamental CPU cycle, including fetching instructions from memory (considering little-endian order and 8-bit memory output), decoding them, and orchestrating their execution.
*   **Register File Design:** Creating a flexible register file system comprising general-purpose, scratch, and address registers, each with specific functionalities and control mechanisms.
*   **Arithmetic Logic Unit (ALU) Implementation:** Designing a fully functional ALU capable of performing various arithmetic, logical, and shift operations on 16-bit data, along with managing status flags (Zero, Carry, Negative, Overflow).
*   **System Integration:** Combining all designed modules (registers, register files, ALU, and memory) into a cohesive CPU datapath that operates under a single clock.
*   **Understanding Instruction Formats:** Working with different instruction formats (with and without address references) and extracting relevant fields (OPCODE, RSEL, ADDRESS, S, DSTREG, SREG1, SREG2) for decoding and execution.

## Project Structure and Components

The project is structured into several interconnected parts, each focusing on a critical component of the custom processor:

### Part 1: Instruction Register (IR)

*   **Description:** Design a 16-bit Instruction Register that can load its Least Significant Byte (LSB) and Most Significant Byte (MSB) independently from an 8-bit memory output over two clock cycles (T=0 for LSB, T=1 for MSB). This IR is central to holding the instruction currently being processed by the control unit.
*   **Functionalities:** Supports loading LSB, MSB, or retaining its value based on `L'/H` and `Write` control signals.

### Part 2: Register Files

This section involves designing different types of register files:

*   **Part 2a: General Purpose & Scratch Registers:**
    *   **Description:** Implement a system of four 16-bit general-purpose registers (R1-R4) and four 16-bit scratch registers (S1-S4). These registers serve as primary data storage for computations.
    *   **Control:** `OutASel` and `OutBSel` select registers for output, while `RegSel` and `ScrSel` enable specific registers for an operation determined by `FunSel`.
    *   **Functionalities:** Registers support operations like decrement, increment, load, clear, write low/high byte, and sign extension, controlled by the `FunSel` signal.

*   **Part 2b: Address Register File (ARF):**
    *   **Description:** Design a file containing three 16-bit address registers: Program Counter (PC), Address Register (AR), and Stack Pointer (SP). These are crucial for memory addressing and program flow control.
    *   **Control:** `OutCSel` and `OutDSel` select address registers for output, and `RegSel` enables specific address registers for an operation determined by `FunSel`.
    *   **Functionalities:** Similar to general-purpose registers, they support operations like decrement, increment, load, clear, write low/high byte, and sign extension.

### Part 3: Arithmetic Logic Unit (ALU)

*   **Description:** Design a 16-bit ALU capable of performing a wide range of arithmetic (addition, subtraction), logical (AND, OR, NOT, XOR, NAND), and shift (Logical Shift Left/Right, Arithmetic Shift Right, Circular Shift Left/Right) operations.
*   **Flags:** The ALU produces four status flags: Zero (Z), Carry (C), Negative (N), and Overflow (O), which are stored in a dedicated Flags Register. The `WF` (Write Flag) signal controls whether these flags are updated.
*   **Control:** `FunSel` directly selects the ALU operation to be performed.

### Part 4: System Organization (Datapath Integration)

*   **Description:** Integrate all designed modules—the Instruction Register, General Purpose Register File, Address Register File, and ALU—into a complete CPU datapath. This includes the necessary multiplexers (`MuxA`, `MuxB`, `MuxC`) to route data between components and memory.
*   **Control Unit Focus:** The final step involves defining the binary codes for the provided instruction set and designing the **hardwired control unit** that generates all necessary control signals (e.g., `FunSel`, `RegSel`, `ScrSel`, `OutASel`, `OutBSel`, `OutCSel`, `OutDSel`, `L'/H`, `Write`, `CS`, `WR'`, `WF`, `Cin`, `MuxASel`, `MuxBSel`, `MuxCSel`) based on the decoded instruction and current clock cycle.
*   **Overall System:** The entire system operates synchronously using a single global clock.

![alt_text](./alu_sys.png)
*The ALU system that needs implementing*

![alt_text](./cpu_sys.png)
*Wiring ALU system and control unit*

![alt_text](./alu_sim.png)
*Simulation of the ALU system*
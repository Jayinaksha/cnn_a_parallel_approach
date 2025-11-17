# 16-bit High-Speed MAC Unit & Image Convolution Engine

## Overview
This project implements an optimized, gate-level **16-bit Multiply-Accumulate (MAC) Unit** in Verilog HDL. The design prioritizes high-speed operation and low latency by utilizing advanced arithmetic architectures: a **Wallace Tree Multiplier** for partial product reduction and a **Hierarchical Carry-Lookahead Adder (CLA)** for accumulation.

Additionally, the project features a "Minimum Hardware" application example: a **2D Image Convolution Engine**. This engine demonstrates resource sharing by performing a 3x3 convolution operation using a single MAC instance sequentially, rather than consuming nine separate multipliers.

## Key Features
* **16-bit x 16-bit Multiplication:** Produces a 32-bit product.
* **33-bit Accumulation:** Handles overflow from repeated additions (Essential for DSP).
* **Optimized Architecture:**
    * **Wallace Tree Multiplier:** Logarithmic delay ($O(\log N)$) instead of linear array delay.
    * **Carry-Lookahead Adder:** Parallel carry computation to minimize ripple delay.
* **Image Processing Application:**
    * Implements a 3x3 Convolution Kernel (Box Blur).
    * Uses a Finite State Machine (FSM) to reuse the single MAC unit 9 times per pixel.
    * Demonstrates extreme area efficiency (Minimum Hardware Design).

## Project Structure

### Source Files (`/src`)
* **`mac_unit.v`**: Top-level module integrating the Multiplier, Adder, and Accumulator.
* **`convolution_engine.v`**: Application module. An FSM that drives the MAC to process a 3x3 pixel window.
* **`multiplier_wallace_tree.v`**: 16x16 multiplier using behavioral summation to infer a compressor tree.
* **`cla_adder_33bit.v`**: A 33-bit adder built from cascaded 4-bit CLA blocks.
* **`Carry_look_ahead_adder.v`**: 4-bit CLA block (Parallel carry logic).
* **`Full_adder.v`**: Basic 1-bit full adder.
* **`accumulator_register.v`**: 33-bit synchronous register with asynchronous reset.

### Simulation Files (`/sim`)
* **`tb_convolution_engine.v`**: The main testbench. It feeds a flattened 9-pixel vector into the engine and verifies the accumulated result against the expected mathematical value.
* **`mac_unit_tb.v`**: (Optional) Unit test for the standalone MAC.

## Theory of Operation

### 1. The MAC Unit
The core operation is $ACC = ACC + (A \times B)$.
1.  **Multiplier:** Inputs A and B are processed by the Wallace Tree logic to produce a 32-bit Product.
2.  **Extension:** The 32-bit product is zero-extended to 33 bits.
3.  **Adder:** The 33-bit CLA adds the extended product to the current Accumulator value.
4.  **Register:** The result is latched on the clock edge.

### 2. The Convolution Engine (Minimum Hardware)
To perform a 3x3 convolution without using 9 hardware multipliers, we use **Time Division Multiplexing**:
* **Input:** A 3x3 pixel window (flattened to a 144-bit vector).
* **FSM Control:**
    * **State 0 (Idle):** Waits for start.
    * **State 1 (Reset):** Clears the MAC accumulator.
    * **State 2 (Compute):** Iterates 9 times. MUXes the correct pixel and kernel weight into the MAC.
    * **State 3 (Done):** Outputs the final sum.
* **Result:** A massive reduction in silicon area compared to a fully parallel approach.

## How to Run Simulation (Vivado)

1.  **Create Project:** Open Xilinx Vivado and create a new RTL project.
2.  **Add Sources:** Import all files listed in the "Source Files" section.
3.  **Add Simulation:** Import `tb_convolution_engine.v`.
4.  **Set Top:** * Right-click `convolution_engine` -> Set as Top (for Synthesis).
    * Right-click `tb_convolution_engine` -> Set as Top (for Simulation).
5.  **Run Simulation:** Click **Run Behavioral Simulation**.

### Expected Output
In the Tcl Console, you should see the debug monitor tracking the accumulation step-by-step:

```text
--- STARTING SIMULATION ---
Time 55000 | Count:  0 | MAC Input A: 10 | MAC Input B: 1 | Current Accum:  0
Time 65000 | Count:  1 | MAC Input A: 10 | MAC Input B: 1 | Current Accum: 10
...
Time 135000 | Count: 8 | MAC Input A: 10 | MAC Input B: 1 | Current Accum: 80
------------------------------------------------
FINAL RESULT: 90 (Expected: 90)
------------------------------------------------
SUCCESS

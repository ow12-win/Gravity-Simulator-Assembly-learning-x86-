# Gravity-Simulator-Assembly-learning-x86-

# Gravity Simulation in x86-64 Assembly

## Overview

This project is a gravity-based simulation written entirely in x86-64 Assembly using NASM on Linux. The program reads a map from standard input, validates the input, and repeatedly applies a set of gravity rules to simulate rocks falling through the environment.

The project focuses on low-level programming concepts including memory management, system calls, string processing, input validation, and simulation logic without relying on high-level language features or external libraries.

---

## Features

* Reads map data directly from standard input
* Validates input size and map contents
* Supports the following map elements:

  * `x` – Rock
  * `o` – Hole
  * `-` – Empty space
* Detects and reports invalid characters
* Simulates gravity by applying movement rules to rocks
* Prints intermediate simulation states
* Uses double buffering to manage state transitions
* Implemented entirely using Linux system calls

---

## Technologies Used

* x86-64 Assembly (NASM)
* Linux System Calls
* ELF64 Executable Format

---

## Program Structure

The project is divided into several stages, each responsible for a specific part of the simulation process.

### Input Handling

The program reads user input directly from standard input into a fixed-size buffer.

Input size validation ensures that the map remains within the supported limits and provides clear error messages when invalid input sizes are detected.

### Map Validation

Before simulation begins, the map is checked to ensure that only valid characters are present.

Accepted characters include:

* `x` (rock)
* `o` (hole)
* `-` (empty space)
* Newline characters

If an invalid character is found, the program immediately reports the error and terminates.

### Map Display

A dedicated printing routine is used throughout the program to display map states at different stages of execution.

This allows the simulation to be visualised after each update cycle.

### Gravity Simulation

The core of the project is the gravity simulation system.

Rules are applied across the map to determine how rocks interact with surrounding cells:

* Rocks fall into empty spaces.
* Rocks stop when reaching the end of a line.
* Rocks remain stationary when blocked by another rock.
* Rocks disappear when falling into a hole.

The simulation repeatedly applies these rules until all required iterations have been completed.

### Double Buffering

To prevent updates from interfering with the current state of the simulation, a second buffer is used to store the next state of the map.

After each simulation step, the buffers are swapped, allowing the program to safely process state changes without corrupting active data.

---

## Key Areas of Development

### Low-Level Memory Management

The project relies heavily on direct memory access and pointer manipulation. Buffers are managed manually, requiring careful handling of addresses, offsets, and data movement throughout the program.

### System Calls

All input, output, and program termination operations are performed using Linux system calls rather than standard libraries. This provides greater insight into how programs interact directly with the operating system.

### String and Character Processing

The simulation requires traversing character arrays, validating input, detecting line boundaries, and modifying map states character by character.

### Control Flow and Logic

Much of the project's complexity comes from implementing branching logic and state transitions using jumps, comparisons, loops, and register management.

### Register Management

The program makes extensive use of general-purpose registers to store pointers, counters, temporary values, and simulation state while preserving data across function calls.

---

## Challenges

Some of the more challenging aspects of the project included:

* Managing program state entirely through registers and memory
* Debugging without the conveniences of higher-level languages
* Implementing simulation logic efficiently in Assembly
* Handling input validation safely
* Maintaining readable and organised code as functionality expanded
* Tracking buffer contents during state transitions

These challenges highlighted the importance of careful planning, testing, and attention to detail when working at a low level.

---

## Future Improvements

Possible future enhancements include:

* Supporting larger maps
* Adding additional object types and interactions
* Improving simulation performance
* Introducing configurable simulation rules
* Expanding visual output and debugging information
* Supporting multiple independent maps within a single execution

---

## Reflection

This project provided experience developing a complete application at a low level using Assembly language. Unlike higher-level languages, every aspect of the program—from memory management to input handling and simulation updates—had to be implemented manually.

Working on the project reinforced the importance of efficient data handling, structured program design, and careful debugging. It also provided a deeper understanding of how software interacts with memory, registers, and the operating system beneath the abstractions typically provided by modern programming languages.

Overall, the project demonstrates an understanding of low-level programming principles and the implementation of a complete simulation system using x86-64 Assembly.

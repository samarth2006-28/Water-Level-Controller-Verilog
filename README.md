# Smart Water Level Controller - FSM Implementation

This project implements a smart water level controller using a Finite State Machine (FSM) in Verilog, designed for learning purposes with Icarus Verilog (iverilog) and GTKWave.

## Project Overview

The water level controller monitors water level in a tank using three sensors (low, medium, high) and automatically controls a pump to maintain optimal water levels. It also includes:
- Automatic mode (FSM controlled)
- Manual mode (user controlled)
- Alarm system for empty tank and sensor errors
- Safety features to prevent dry running

## FSM States

The controller operates in 6 states:

1. **IDLE (000)**: Initial/standby state
2. **FILLING (001)**: Pump is active, filling the tank
3. **FULL (010)**: Tank is full, pump is off
4. **DRAINING (011)**: Water level is decreasing naturally
5. **EMPTY (100)**: Tank is empty, alarm is activated
6. **ALERT (101)**: Sensor error or abnormal condition detected

## Files

- `water_level_controller.v` - Main FSM module
- `tb_water_level_controller.v` - Testbench for simulation
- `README.md` - This file

## Prerequisites

1. **Icarus Verilog (iverilog)**: Verilog compiler and simulator
   - Download from: http://iverilog.icarus.com/
   - Or install via package manager:
     - Windows: Download installer from official site
     - Linux: `sudo apt-get install iverilog`
     - Mac: `brew install icarus-verilog`

2. **GTKWave**: Waveform viewer
   - Download from: http://gtkwave.sourceforge.net/
   - Or install via package manager:
     - Linux: `sudo apt-get install gtkwave`
     - Mac: `brew install gtkwave`

## Compilation and Simulation

### Step 1: Compile the Design

Open a terminal/command prompt in the project directory and run:

```bash
iverilog -o water_level_controller_tb water_level_controller.v tb_water_level_controller.v
```

This command:
- `iverilog`: The compiler
- `-o water_level_controller_tb`: Specifies the output executable name
- `water_level_controller.v`: Main module file
- `tb_water_level_controller.v`: Testbench file

**Expected Output**: If successful, you should see no errors. The executable `water_level_controller_tb` (or `water_level_controller_tb.exe` on Windows) will be created.

### Step 2: Run the Simulation

```bash
vvp water_level_controller_tb
```

Or on Windows:
```bash
vvp water_level_controller_tb.exe
```

This command:
- `vvp`: Verilog simulator (comes with iverilog)
- Runs the compiled testbench

**Expected Output**: You should see test case messages printed to the console, and a file named `water_level_controller.vcd` will be created.

### Step 3: View Waveforms in GTKWave

```bash
gtkwave water_level_controller.vcd
```

This opens GTKWave with the waveform file. In GTKWave:
1. In the left panel (SST), expand the hierarchy to find `tb_water_level_controller`
2. Select signals you want to view (clk, reset, sensors, state, pump_on, alarm)
3. Drag them to the waveform viewer on the right
4. Use zoom controls to examine the signals

### Quick Script (Optional)

For convenience, you can create a script:

**Windows (run_sim.bat)**:
```batch
@echo off
echo Compiling...
iverilog -o water_level_controller_tb water_level_controller.v tb_water_level_controller.v
if %errorlevel% neq 0 (
    echo Compilation failed!
    pause
    exit /b 1
)
echo Running simulation...
vvp water_level_controller_tb
if %errorlevel% neq 0 (
    echo Simulation failed!
    pause
    exit /b 1
)
echo Opening GTKWave...
gtkwave water_level_controller.vcd
```

**Linux/Mac (run_sim.sh)**:
```bash
#!/bin/bash
echo "Compiling..."
iverilog -o water_level_controller_tb water_level_controller.v tb_water_level_controller.v
if [ $? -ne 0 ]; then
    echo "Compilation failed!"
    exit 1
fi
echo "Running simulation..."
vvp water_level_controller_tb
if [ $? -ne 0 ]; then
    echo "Simulation failed!"
    exit 1
fi
echo "Opening GTKWave..."
gtkwave water_level_controller.vcd
```

## Understanding the Code

### Module Structure

1. **Inputs**: Clock, reset, sensors, and control signals
2. **State Register**: Stores current FSM state
3. **Next State Logic**: Determines next state based on current state and inputs
4. **Output Logic**: Generates outputs (pump, alarm) based on current state

### Key Verilog Concepts Used

- **`reg`**: Used for signals that are assigned inside always blocks
- **`wire`**: Used for signals that are assigned continuously or connect modules
- **`always @(posedge clk)`**: Sequential logic (state register)
- **`always @(*)`**: Combinational logic (next state and output logic)
- **`case` statement**: Used for state machine logic
- **`localparam`**: Used to define state constants
- **`$dumpfile` and `$dumpvars`**: Used in testbench to generate waveform files

### State Transition Logic

- **IDLE → FILLING**: When low sensor detects water, start filling
- **FILLING → FULL**: When high sensor activates, stop filling
- **FULL → DRAINING**: When high sensor turns off but medium is still on
- **DRAINING → EMPTY**: When only low sensor is active
- **EMPTY → FILLING**: When water is detected again
- **Any → ALERT**: When all sensors are off (error condition)

## Test Cases

The testbench includes 10 test cases:
1. Reset functionality
2. Empty tank detection
3. Filling process
4. Tank full detection
5. Water level drop
6. Tank empty again
7. Sensor error detection
8. Recovery from alert
9. Manual mode operation
10. Complete cycle test

## Troubleshooting

### Compilation Errors
- Check that all files are in the same directory
- Verify iverilog is installed correctly: `iverilog -v`
- Ensure file names match exactly (case-sensitive on Linux/Mac)

### Simulation Errors
- Make sure compilation succeeded
- Check for syntax errors in the console output

### GTKWave Not Opening
- Verify GTKWave is installed: `gtkwave --version`
- Check that `.vcd` file was created
- Try opening GTKWave first, then File → Open → Select `.vcd` file

## Learning Objectives

By studying this code, you will learn:
1. Basic Verilog syntax and structure
2. FSM design and implementation
3. Sequential vs. combinational logic
4. Testbench creation and simulation
5. Waveform analysis using GTKWave
6. State encoding and state transition logic

## Modifications You Can Try

1. Add more states (e.g., PRE_FILLING, MAINTENANCE)
2. Add a timer-based delay before state transitions
3. Add multiple tanks with inter-tank communication
4. Implement different alarm types (warning vs. critical)
5. Add a display output to show current water level percentage

## License

This is an educational project designed for learning purposes.

## Author Notes

This implementation uses only basic Verilog constructs suitable for beginners. Advanced features like SystemVerilog, assertions, and complex data types are intentionally avoided to focus on fundamental concepts.


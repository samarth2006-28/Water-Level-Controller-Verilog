#!/bin/bash
# ============================================================================
# Shell script to compile and simulate water level controller
# For Linux/Mac users - run with: ./run_sim.sh
# ============================================================================

echo "========================================"
echo "Water Level Controller - Simulation"
echo "========================================"
echo ""

echo "[1/3] Compiling Verilog files..."
iverilog -o water_level_controller_tb water_level_controller.v tb_water_level_controller.v
if [ $? -ne 0 ]; then
    echo ""
    echo "ERROR: Compilation failed!"
    echo "Please check for syntax errors in your Verilog files."
    exit 1
fi
echo "Compilation successful!"
echo ""

echo "[2/3] Running simulation..."
vvp water_level_controller_tb
if [ $? -ne 0 ]; then
    echo ""
    echo "ERROR: Simulation failed!"
    exit 1
fi
echo "Simulation completed successfully!"
echo "Waveform file created: water_level_controller.vcd"
echo ""

echo "[3/3] Opening GTKWave..."
gtkwave water_level_controller.vcd
if [ $? -ne 0 ]; then
    echo ""
    echo "WARNING: Could not open GTKWave automatically."
    echo "Please open GTKWave manually and load water_level_controller.vcd"
    exit 1
fi

echo ""
echo "Done! Check GTKWave window for waveforms."


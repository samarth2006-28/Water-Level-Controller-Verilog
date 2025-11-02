@echo off
REM ============================================================================
REM Batch script to compile and simulate water level controller
REM For Windows users - double-click this file or run from command prompt
REM ============================================================================

echo ========================================
echo Water Level Controller - Simulation
echo ========================================
echo.

echo [1/3] Compiling Verilog files...
iverilog -o water_level_controller_tb water_level_controller.v tb_water_level_controller.v
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Compilation failed!
    echo Please check for syntax errors in your Verilog files.
    pause
    exit /b 1
)
echo Compilation successful!
echo.

echo [2/3] Running simulation...
vvp water_level_controller_tb
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Simulation failed!
    pause
    exit /b 1
)
echo Simulation completed successfully!
echo Waveform file created: water_level_controller.vcd
echo.

echo [3/3] Opening GTKWave...
gtkwave water_level_controller.vcd
if %errorlevel% neq 0 (
    echo.
    echo WARNING: Could not open GTKWave automatically.
    echo Please open GTKWave manually and load water_level_controller.vcd
    pause
    exit /b 1
)

echo.
echo Done! Check GTKWave window for waveforms.
pause


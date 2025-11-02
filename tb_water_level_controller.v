// ============================================================================
// Testbench for Smart Water Level Controller
// ============================================================================
// This testbench module tests the water level controller FSM
// It generates clock, reset, and sensor inputs to verify correct operation

`timescale 1ns/1ps  // Time unit: 1ns, precision: 1ps

module tb_water_level_controller;

// ============================================================================
// Signal Declarations
// ============================================================================
// These are the signals that connect to our module
reg clk;              // Clock signal
reg reset;            // Reset signal
reg sensor_low;       // Low level sensor
reg sensor_medium;    // Medium level sensor
reg sensor_high;      // High level sensor
reg manual_mode;      // Manual mode control
reg manual_pump;      // Manual pump control (single bit)

// These are the outputs from our module
wire pump_on;         // Pump control output
wire alarm;           // Alarm output
wire [2:0] state;      // State output (for debugging)

// ============================================================================
// Instantiate the Module Under Test (MUT)
// ============================================================================
// This creates an instance of our water level controller
// We connect the signals using positional assignment
water_level_controller dut (
    .clk(clk),
    .reset(reset),
    .sensor_low(sensor_low),
    .sensor_medium(sensor_medium),
    .sensor_high(sensor_high),
    .manual_mode(manual_mode),
    .manual_pump(manual_pump),
    .pump_on(pump_on),
    .alarm(alarm),
    .state(state)
);

// ============================================================================
// Clock Generation
// ============================================================================
// This initial block generates a clock signal
// Clock period: 10ns (5ns high, 5ns low = 50MHz clock)
initial begin
    clk = 1'b0;  // Start clock at 0
    forever begin
        #5 clk = ~clk;  // Toggle clock every 5ns
    end
end

// ============================================================================
// Waveform Dump
// ============================================================================
// This creates a VCD file that can be viewed in gtkwave
initial begin
    // Create a waveform file named "water_level_controller.vcd"
    $dumpfile("water_level_controller.vcd");
    
    // Dump all variables in this module and sub-modules
    // Arguments: level (0 = all), module name
    $dumpvars(0, tb_water_level_controller);
    
    // Print a message to indicate simulation start
    $display("Simulation started at time %0t", $time);
end

// ============================================================================
// Test Sequence
// ============================================================================
// This initial block contains our test cases
initial begin
    // Initialize all inputs to known values
    reset = 1'b0;
    sensor_low = 1'b0;
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    manual_mode = 1'b0;
    manual_pump = 1'b0;
    
    // Wait a bit for signals to settle
    #10;
    
    // ========================================================================
    // Test Case 1: Reset Test
    // ========================================================================
    $display("\n=== Test Case 1: Reset Test ===");
    reset = 1'b1;  // Assert reset
    #20;            // Wait 2 clock cycles
    reset = 1'b0;   // De-assert reset
    #10;            // Wait for state to update
    $display("After reset - State: %b, Pump: %b, Alarm: %b", state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 2: Empty Tank -> Start Filling
    // ========================================================================
    $display("\n=== Test Case 2: Empty Tank -> Start Filling ===");
    // Set sensors to show empty tank
    sensor_low = 1'b1;      // Only low sensor active
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    #20;  // Wait 2 clock cycles
    
    $display("Empty tank detected - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 3: Filling Process
    // ========================================================================
    $display("\n=== Test Case 3: Filling Process ===");
    // Water level rises - medium sensor activates
    sensor_low = 1'b1;
    sensor_medium = 1'b1;   // Medium sensor now active
    sensor_high = 1'b0;
    #20;
    
    $display("Medium level reached - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 4: Tank Becomes Full
    // ========================================================================
    $display("\n=== Test Case 4: Tank Becomes Full ===");
    // Water level reaches high sensor
    sensor_low = 1'b1;
    sensor_medium = 1'b1;
    sensor_high = 1'b1;     // High sensor activates
    #20;
    
    $display("Tank full - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 5: Water Level Drops
    // ========================================================================
    $display("\n=== Test Case 5: Water Level Drops ===");
    // High sensor turns off, but medium still on (draining)
    sensor_low = 1'b0;
    sensor_medium = 1'b1;
    sensor_high = 1'b0;
    #20;
    
    $display("Water level dropping - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 6: Tank Becomes Empty Again
    // ========================================================================
    $display("\n=== Test Case 6: Tank Becomes Empty Again ===");
    // Only low sensor active
    sensor_low = 1'b1;
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    #20;
    
    $display("Tank empty - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 7: Sensor Error (All Sensors Off)
    // ========================================================================
    $display("\n=== Test Case 7: Sensor Error Detection ===");
    // All sensors off - this should trigger alert
    sensor_low = 1'b0;
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    #20;
    
    $display("Sensor error detected - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 8: Recovery from Alert
    // ========================================================================
    $display("\n=== Test Case 8: Recovery from Alert ===");
    // Sensors return to normal
    sensor_low = 1'b1;
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    #20;
    
    $display("Recovered from alert - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    // ========================================================================
    // Test Case 9: Manual Mode
    // ========================================================================
    $display("\n=== Test Case 9: Manual Mode Test ===");
    manual_mode = 1'b1;      // Enable manual mode
    manual_pump = 1'b1;      // Turn pump on manually
    #20;
    
    $display("Manual mode - Pump controlled manually - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    manual_pump = 1'b0;      // Turn pump off manually
    #20;
    
    $display("Manual mode - Pump off - State: %b, Pump: %b, Alarm: %b", 
             state, pump_on, alarm);
    
    manual_mode = 1'b0;      // Return to automatic mode
    #20;
    
    // ========================================================================
    // Test Case 10: Complete Cycle
    // ========================================================================
    $display("\n=== Test Case 10: Complete Cycle ===");
    // Reset to start
    reset = 1'b1;
    #20;
    reset = 1'b0;
    #10;
    
    // Empty -> Filling -> Full -> Draining -> Empty cycle
    sensor_low = 1'b1;
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    $display("Step 1 - Empty: State=%b, Pump=%b", state, pump_on);
    #40;
    
    sensor_low = 1'b1;
    sensor_medium = 1'b1;
    sensor_high = 1'b0;
    $display("Step 2 - Filling: State=%b, Pump=%b", state, pump_on);
    #40;
    
    sensor_low = 1'b1;
    sensor_medium = 1'b1;
    sensor_high = 1'b1;
    $display("Step 3 - Full: State=%b, Pump=%b", state, pump_on);
    #40;
    
    sensor_low = 1'b0;
    sensor_medium = 1'b1;
    sensor_high = 1'b0;
    $display("Step 4 - Draining: State=%b, Pump=%b", state, pump_on);
    #40;
    
    sensor_low = 1'b1;
    sensor_medium = 1'b0;
    sensor_high = 1'b0;
    $display("Step 5 - Empty: State=%b, Pump=%b, Alarm=%b", state, pump_on, alarm);
    #40;
    
    // ========================================================================
    // End Simulation
    // ========================================================================
    $display("\n=== Simulation Complete ===");
    $display("Total simulation time: %0t ns", $time);
    $finish;  // End the simulation
end

// ============================================================================
// Monitor Block (Optional - for continuous monitoring)
// ============================================================================
// This block prints whenever specified signals change
// Uncomment to use for debugging
/*
initial begin
    $monitor("Time=%0t | Reset=%b | Sensors: L=%b M=%b H=%b | State=%b | Pump=%b | Alarm=%b",
             $time, reset, sensor_low, sensor_medium, sensor_high, state, pump_on, alarm);
end
*/

endmodule


// ============================================================================
// Smart Water Level Controller - FSM Implementation
// ============================================================================
// This module implements a finite state machine to control water level
// in a tank using basic Verilog constructs suitable for learning

module water_level_controller(
    input wire clk,              // Clock signal - drives state transitions
    input wire reset,            // Reset signal - active high, resets to IDLE state
    input wire sensor_low,       // Sensor detects low water level (active high)
    input wire sensor_medium,     // Sensor detects medium water level (active high)
    input wire sensor_high,      // Sensor detects high water level (active high)
    input wire manual_mode,      // Manual override mode (1 = manual, 0 = auto)
    input wire manual_pump,      // Manual pump control (only works in manual mode)
    
    output reg pump_on,          // Pump control signal (1 = pump ON, 0 = pump OFF)
    output reg alarm,            // Alarm signal (1 = alarm ON, 0 = alarm OFF)
    output reg [2:0] state       // Current state (for debugging - 3 bits to represent states)
);

// ============================================================================
// State Definitions
// ============================================================================
// We use localparam to define state constants
// Each state is assigned a 3-bit binary value
localparam IDLE     = 3'b000;  // State 0: Initial/standby state
localparam FILLING  = 3'b001;  // State 1: Pump is filling the tank
localparam FULL     = 3'b010;  // State 2: Tank is full, pump stopped
localparam DRAINING = 3'b011;  // State 3: Water is being drained (pump off)
localparam EMPTY    = 3'b100;  // State 4: Tank is empty
localparam ALERT    = 3'b101;  // State 5: Alert state (overflow or error)

// ============================================================================
// Internal State Register
// ============================================================================
// reg variable to store the current state
// This is updated on every positive edge of clock
reg [2:0] current_state;
reg [2:0] next_state;  // Next state to transition to

// ============================================================================
// State Register (Sequential Logic)
// ============================================================================
// This always block handles state transitions
// It runs on every positive edge of the clock
always @(posedge clk or posedge reset) begin
    if (reset == 1'b1) begin
        // If reset is high, go to IDLE state
        current_state <= IDLE;
    end else begin
        // Otherwise, transition to next state
        current_state <= next_state;
    end
end

// ============================================================================
// Next State Logic (Combinational Logic)
// ============================================================================
// This always block determines what the next state should be
// It runs whenever any input changes
always @(*) begin
    // Default: stay in current state (prevents latch inference)
    next_state = current_state;
    
    // Check if we're in manual mode first
    if (manual_mode == 1'b1) begin
        // Manual mode: state doesn't change, pump controlled by manual_pump
        next_state = current_state;
    end else begin
        // Automatic mode: FSM controls the state
        case (current_state)
            IDLE: begin
                // From IDLE: check water level
                if (sensor_low == 1'b1 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // Only low sensor active - need to fill
                    next_state = FILLING;
                end else if (sensor_high == 1'b1) begin
                    // High sensor active - tank is full
                    next_state = FULL;
                end else if (sensor_low == 1'b0 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // No sensors active - tank might be empty
                    next_state = EMPTY;
                end
                // Otherwise, stay in IDLE
            end
            
            FILLING: begin
                // From FILLING: check if we should stop filling
                if (sensor_high == 1'b1) begin
                    // High sensor activated - tank is full, stop filling
                    next_state = FULL;
                end else if (sensor_low == 1'b0 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // All sensors off - possible error, go to alert
                    next_state = ALERT;
                end
                // Otherwise, keep filling (stay in FILLING state)
            end
            
            FULL: begin
                // From FULL: check if water level drops
                if (sensor_high == 1'b0 && sensor_medium == 1'b1) begin
                    // High sensor off, medium on - water level dropped
                    next_state = DRAINING;
                end else if (sensor_low == 1'b0 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // All sensors off - possible error
                    next_state = ALERT;
                end
                // Otherwise, stay in FULL state
            end
            
            DRAINING: begin
                // From DRAINING: check water level
                if (sensor_low == 1'b1 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // Only low sensor active - tank getting low
                    next_state = EMPTY;
                end else if (sensor_high == 1'b1) begin
                    // High sensor active again - back to full
                    next_state = FULL;
                end else if (sensor_low == 1'b0 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // All sensors off - possible error
                    next_state = ALERT;
                end
                // Otherwise, stay in DRAINING state
            end
            
            EMPTY: begin
                // From EMPTY: check if water is being added
                if (sensor_low == 1'b1 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // Low sensor active - still empty but detected
                    next_state = EMPTY;
                end else if (sensor_medium == 1'b1 || sensor_high == 1'b1) begin
                    // Water detected - start filling
                    next_state = FILLING;
                end else if (sensor_low == 1'b0 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // All sensors off - possible error, stay in EMPTY or go to alert
                    next_state = ALERT;
                end
            end
            
            ALERT: begin
                // From ALERT: wait for normal sensor readings
                if (sensor_low == 1'b1 && sensor_medium == 1'b0 && sensor_high == 1'b0) begin
                    // Normal reading - go to EMPTY
                    next_state = EMPTY;
                end else if (sensor_high == 1'b1) begin
                    // Normal reading - go to FULL
                    next_state = FULL;
                end else if (sensor_medium == 1'b1 && sensor_high == 1'b0) begin
                    // Normal reading - go to IDLE
                    next_state = IDLE;
                end
                // Otherwise, stay in ALERT
            end
            
            default: begin
                // Default case: go to IDLE if unknown state
                next_state = IDLE;
            end
        endcase
    end
end

// ============================================================================
// Output Logic (Combinational Logic)
// ============================================================================
// This always block determines the output signals based on current state
// It runs whenever current_state or inputs change
always @(*) begin
    // Default values for outputs
    pump_on = 1'b0;  // Pump is OFF by default
    alarm = 1'b0;     // Alarm is OFF by default
    
    // Assign current state to output for debugging
    state = current_state;
    
    // Check manual mode first
    if (manual_mode == 1'b1) begin
        // Manual mode: pump controlled by manual_pump input
        pump_on = manual_pump;
        alarm = 1'b0;  // No alarm in manual mode
    end else begin
        // Automatic mode: outputs based on state
        case (current_state)
            IDLE: begin
                pump_on = 1'b0;  // Pump OFF in idle
                alarm = 1'b0;     // No alarm
            end
            
            FILLING: begin
                pump_on = 1'b1;  // Pump ON to fill tank
                alarm = 1'b0;     // No alarm during filling
            end
            
            FULL: begin
                pump_on = 1'b0;  // Pump OFF when full
                alarm = 1'b0;     // No alarm (normal state)
            end
            
            DRAINING: begin
                pump_on = 1'b0;  // Pump OFF (water draining naturally or by other means)
                alarm = 1'b0;     // No alarm
            end
            
            EMPTY: begin
                pump_on = 1'b0;  // Pump OFF when empty (prevents dry run)
                alarm = 1'b1;     // Alarm ON - tank is empty
            end
            
            ALERT: begin
                pump_on = 1'b0;  // Pump OFF during alert
                alarm = 1'b1;     // Alarm ON - sensor error detected
            end
            
            default: begin
                pump_on = 1'b0;  // Safe default
                alarm = 1'b1;     // Alarm on unknown state
            end
        endcase
    end
end

endmodule


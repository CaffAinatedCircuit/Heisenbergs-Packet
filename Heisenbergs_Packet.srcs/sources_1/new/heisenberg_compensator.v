////////////////////////////////////////////////////////////////////////////////
// MODULE: heisenberg_compensator
// Purpose: Core logic that enforces the Heisenberg limit and implements
//          the observer effect.
// 
// ?x · ?p = 12 is maintained ALWAYS.
// If observer probes a lane, system reacts by collapsing ?x and expanding ?p.
////////////////////////////////////////////////////////////////////////////////
module heisenberg_compensator (
    input  wire clk,
    input  wire rst_n,
    input  wire [11:0] observer_probe_mask,  // Which lanes are being measured?
    input  wire [3:0]  requested_delta_x,    // User's desired lane count
    
    output reg  [3:0]  actual_delta_x,      // After observation, this may change
    output reg  [3:0]  actual_delta_p,      // Automatically adjusted
    output reg  [11:0] quantum_state        // Hash of current system state
);

    // Count safe (unobserved) lanes
    integer observed_lanes;
    integer safe_lanes;
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            actual_delta_x  <= 4'd12;
            actual_delta_p  <= 4'd1;
            quantum_state   <= 12'h000;
        end else begin
            // Step 1: Count how many lanes are being observed
            observed_lanes = 0;
            for (i = 0; i < 12; i = i + 1) begin
                if (observer_probe_mask[i]) observed_lanes = observed_lanes + 1;
            end

            // Step 2: Calculate available lanes
            safe_lanes = 12 - observed_lanes;

            // Step 3: Clamp requested_delta_x to what's actually available
            // This is the "Wave Function Collapse" moment
            if (safe_lanes == 0) begin
                actual_delta_x <= 4'd1;      // Complete collapse: single lane
                actual_delta_p <= 4'd12;     // Maximum scrambling as compensation
            end else if (requested_delta_x > safe_lanes) begin
                // User asked for more lanes than are available
                actual_delta_x <= safe_lanes;
                // Auto-adjust ?p to maintain the limit
                case (safe_lanes)
                    'd12: actual_delta_p <= 4'd1;
                    'd6:  actual_delta_p <= 4'd2;
                    'd4:  actual_delta_p <= 4'd3;
                    'd3:  actual_delta_p <= 4'd4;
                    'd2:  actual_delta_p <= 4'd6;
                    'd1:  actual_delta_p <= 4'd12;
                    default: actual_delta_p <= 4'd12;
                endcase
            end else begin
                // User request is satisfied, but still apply Heisenberg limit
                actual_delta_x <= requested_delta_x;
                case (requested_delta_x)
                    'd12: actual_delta_p <= 4'd1;
                    'd6:  actual_delta_p <= 4'd2;
                    'd4:  actual_delta_p <= 4'd3;
                    'd3:  actual_delta_p <= 4'd4;
                    'd2:  actual_delta_p <= 4'd6;
                    'd1:  actual_delta_p <= 4'd12;
                    default: actual_delta_p <= 4'd12;
                endcase
            end

            // Step 4: Update quantum state (hash-like function)
            quantum_state <= {observer_probe_mask[5:0], actual_delta_x, actual_delta_p};
        end
    end

endmodule
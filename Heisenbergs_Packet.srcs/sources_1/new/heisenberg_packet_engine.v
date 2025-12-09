////////////////////////////////////////////////////////////////////////////////
// MODULE: heisenberg_packet_engine (Top-Level Transmitter)
// Purpose: Complete packet transmission with self-routing capability
////////////////////////////////////////////////////////////////////////////////
module heisenberg_packet_engine (
    input  wire        clk,
    input  wire        rst_n,

    input  wire [11:0] payload_in,
    input  wire        valid_in,
    output wire        ready_out,          // <-- keep as wire

    input  wire [3:0]  requested_delta_x,
    input  wire [11:0] observer_probe_mask,

    output wire [11:0] lanes_out,
    output wire [11:0] lane_valid,
    output wire [3:0]  actual_delta_x_out,
    output wire [3:0]  actual_delta_p_out,
    output wire [11:0] quantum_state_out
);

    wire [3:0] delta_x;
    wire [3:0] delta_p;
    wire [11:0] scrambled_data;
    wire        gearbox_ready;            // internal wire

    // Compensator
    heisenberg_compensator compensator (
        .clk                (clk),
        .rst_n              (rst_n),
        .observer_probe_mask(observer_probe_mask),
        .requested_delta_x  (requested_delta_x),
        .actual_delta_x     (delta_x),
        .actual_delta_p     (delta_p),
        .quantum_state      (quantum_state_out)
    );

    // Scrambler
    heisenberg_scrambler scrambler (
        .clk     (clk),
        .rst_n   (rst_n),
        .data_in (payload_in),
        .delta_p (delta_p),
        .data_out(scrambled_data)
    );

    // Gearbox
    heisenberg_gearbox gearbox (
        .clk      (clk),
        .rst_n    (rst_n),
        .data_in  (scrambled_data),
        .delta_x  (delta_x),
        .valid_in (valid_in),
        .lane_out (lanes_out),
        .lane_valid(lane_valid),
        .ready    (gearbox_ready)        // driven here
    );

    // Single continuous assignment of module output
    assign ready_out         = gearbox_ready;
    assign actual_delta_x_out= delta_x;
    assign actual_delta_p_out= delta_p;

endmodule

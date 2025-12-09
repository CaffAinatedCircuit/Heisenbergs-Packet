`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.12.2025 10:52:51
// Design Name: 
// Module Name: heisenberg_packet_deserializer
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


////////////////////////////////////////////////////////////////////////////////
// MODULE: heisenberg_packet_deserializer (Top-Level Receiver)
// Purpose: Reconstruct the packet from delta_x lanes, handling scrambling
////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ps

module heisenberg_packet_deserializer (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [11:0] lanes_in,
    input  wire [11:0] lane_valid_in,
    input  wire [3:0]  delta_x_in,
    input  wire [3:0]  delta_p_in,

    output reg  [11:0] payload_out,
    output reg         valid_out
);

    reg [11:0] recombined_data;

    // Step 1: Recombine lanes into 12-bit word (registered, not procedural assign)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            recombined_data <= 12'h000;
        end else begin
            // For now, assume gearbox already packed data correctly into lanes_in.
            // If delta_x < 12, you can later add specific unpacking logic here.
            recombined_data <= lanes_in;
        end
    end

    // Step 2: Descramble (inverse of simple rotations)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            payload_out <= 12'h000;
            valid_out   <= 1'b0;
        end else begin
            case (delta_p_in)
                4'd1:  payload_out <= recombined_data;
                4'd2:  payload_out <= {recombined_data[1:0],  recombined_data[11:2]};
                4'd3:  payload_out <= {recombined_data[2:0],  recombined_data[11:3]};
                4'd4:  payload_out <= {recombined_data[3:0],  recombined_data[11:4]};
                4'd6:  payload_out <= {recombined_data[5:0],  recombined_data[11:6]};
                4'd12: payload_out <= recombined_data; // for now keep symmetric
                default: payload_out <= recombined_data;
            endcase

            valid_out <= |lane_valid_in;
        end
    end

endmodule

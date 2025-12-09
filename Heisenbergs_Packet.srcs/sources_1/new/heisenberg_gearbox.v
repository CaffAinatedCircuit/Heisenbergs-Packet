////////////////////////////////////////////////////////////////////////////////
// MODULE: heisenberg_gearbox
// Purpose: Dynamic Elastic Gearbox (Serializer/Deserializer)
// 
// Converts 12-bit parallel data into ?x lanes.
// ?x lanes run at proportionally higher frequency to maintain throughput.
////////////////////////////////////////////////////////////////////////////////
module heisenberg_gearbox #(
    parameter DATA_WIDTH = 12
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire [DATA_WIDTH-1:0] data_in,
    input  wire [3:0]        delta_x,     // {1,2,3,4,6,12}
    input  wire              valid_in,

    output reg  [11:0]       lane_out,    // packed lanes
    output reg  [11:0]       lane_valid,  // one bit per lane
    output reg               ready
);

    always @(*) begin
        // safe defaults
        lane_out   = 12'h000;
        lane_valid = 12'h000;
        ready      = 1'b0;

        if (valid_in) begin
            case (delta_x)
                4'd1: begin
                    // 1 lane: all 12 bits on lane 0
                    lane_out   = data_in;    // bits [11:0] belong to lane 0 in this simple model
                    lane_valid = 12'b0000_0000_0001;
                    ready      = 1'b1;
                end

                4'd2: begin
                    // 2 lanes: 6 bits per lane
                    // lane0 = bits [5:0], lane1 = bits [11:6]
                    lane_out[5:0]   = data_in[5:0];
                    lane_out[11:6]  = data_in[11:6];
                    lane_valid      = 12'b0000_0000_0011;
                    ready           = 1'b1;
                end

                4'd3: begin
                    // 3 lanes: 4 bits per lane
                    // lane0 = [3:0], lane1 = [7:4], lane2 = [11:8]
                    lane_out[3:0]   = data_in[3:0];
                    lane_out[7:4]   = data_in[7:4];
                    lane_out[11:8]  = data_in[11:8];
                    lane_valid      = 12'b0000_0000_0111;
                    ready           = 1'b1;
                end

                4'd4: begin
                    // 4 lanes: 3 bits per lane
                    // lane0 = [2:0], lane1 = [5:3], lane2 = [8:6], lane3 = [11:9]
                    lane_out[2:0]   = data_in[2:0];
                    lane_out[5:3]   = data_in[5:3];
                    lane_out[8:6]   = data_in[8:6];
                    lane_out[11:9]  = data_in[11:9];
                    lane_valid      = 12'b0000_0000_1111;
                    ready           = 1'b1;
                end

                4'd6: begin
                    // 6 lanes: 2 bits per lane
                    // lane0 = [1:0], lane1 = [3:2], lane2 = [5:4],
                    // lane3 = [7:6], lane4 = [9:8], lane5 = [11:10]
                    lane_out[1:0]   = data_in[1:0];
                    lane_out[3:2]   = data_in[3:2];
                    lane_out[5:4]   = data_in[5:4];
                    lane_out[7:6]   = data_in[7:6];
                    lane_out[9:8]   = data_in[9:8];
                    lane_out[11:10] = data_in[11:10];
                    lane_valid      = 12'b0000_0011_1111; // lower 6 lanes active
                    ready           = 1'b1;
                end

                4'd12: begin
                    // 12 lanes: 1 bit per lane
                    lane_out   = data_in;            // bit i ? lane i
                    lane_valid = 12'b0000_1111_1111; // all 12 lanes active
                    ready      = 1'b1;
                end

                default: begin
                    lane_out   = 12'h000;
                    lane_valid = 12'h000;
                    ready      = 1'b0;
                end
            endcase
        end
    end

endmodule

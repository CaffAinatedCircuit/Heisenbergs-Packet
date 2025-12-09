////////////////////////////////////////////////////////////////////////////////
// MODULE: heisenberg_scrambler
// Purpose: Variable-depth bit interleaver/permuter
// 
// When ?p is HIGH, bits get scrambled maximally.
// When ?p is LOW, bits pass through cleanly.
////////////////////////////////////////////////////////////////////////////////
module heisenberg_scrambler #(
    parameter WIDTH = 12  // Must match system bus width
) (
    input  wire clk,
    input  wire rst_n,
    input  wire [WIDTH-1:0] data_in,
    input  wire [3:0] delta_p,  // Scramble depth: {1,2,3,4,6,12}
    output reg  [WIDTH-1:0] data_out
);

    // Internal state for LFSR-based pseudo-random permutation
    reg [11:0] lfsr;
    reg [11:0] permutation_idx [11:0];
    integer i, j;
    wire [11:0] barrel_shift_amt;

    // LFSR for deterministic pseudo-randomness (Galois LFSR, 12-bit polynomial)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            lfsr <= 12'hACE;  // Magic seed (Acknowledgment of Certainty Erasure)
        end else begin
            // Galois LFSR: tap at positions 11, 8, 4, 1
            lfsr <= {lfsr[10:0], lfsr[11] ^ lfsr[8] ^ lfsr[4] ^ lfsr[1]};
        end
    end

    // Permutation index generator based on delta_p
    always @(*) begin
        // Generate a permutation table
        // The higher delta_p, the more chaotic the permutation
        for (i = 0; i < WIDTH; i = i + 1) begin
            permutation_idx[i] = (i + lfsr) % WIDTH;
        end
    end

    // Barrel shifter: Apply variable rotation based on delta_p
    assign barrel_shift_amt = (delta_p << 1);  // ?p controls rotation amount

    // Combinational permutation logic
    always @(*) begin
        case (delta_p)
            4'd1: begin
                // ?p = 1: Minimal scrambling (no shift)
                data_out = data_in;
            end
            4'd2: begin
                // ?p = 2: Light shuffle (2-bit rotate)
                data_out = {data_in[9:0], data_in[11:10]};
            end
            4'd3: begin
                // ?p = 3: Moderate shuffle (3-bit rotate)
                data_out = {data_in[8:0], data_in[11:9]};
            end
            4'd4: begin
                // ?p = 4: Heavy shuffle (4-bit rotate)
                data_out = {data_in[7:0], data_in[11:8]};
            end
            4'd6: begin
                // ?p = 6: Severe scramble (6-bit rotate)
                data_out = {data_in[5:0], data_in[11:6]};
            end
            4'd12: begin
                // ?p = 12: Maximum uncertainty (swap nibbles + rotate)
                // This creates maximum temporal entropy
                data_out = {data_in[0], data_in[11:1]} ^ lfsr;
            end
            default: begin
                data_out = data_in;
            end
        endcase
    end

endmodule

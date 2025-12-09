`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.12.2025 11:07:57
// Design Name: 
// Module Name: tb_heisenberg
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

`timescale 1ns/1ps

module tb_heisenberg;

    // ------------------------------------------------------------------------
    // DUT interface signals
    // ------------------------------------------------------------------------
    logic         clk;
    logic         rst_n;

    logic  [11:0] payload_in;
    logic         valid_in;
    logic         ready_out;

    logic  [3:0]  requested_delta_x;
    logic  [11:0] observer_probe_mask;

    logic  [11:0] lanes_out;
    logic  [11:0] lane_valid;
    logic  [3:0]  actual_delta_x_out;
    logic  [3:0]  actual_delta_p_out;
    logic  [11:0] quantum_state_out;

    logic  [11:0] payload_out;
    logic         payload_valid_out;

    // ------------------------------------------------------------------------
    // Clock: 100 MHz
    // ------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ------------------------------------------------------------------------
    // DUT TX
    // ------------------------------------------------------------------------
    heisenberg_packet_engine dut_tx (
        .clk                 (clk),
        .rst_n               (rst_n),
        .payload_in          (payload_in),
        .valid_in            (valid_in),
        .ready_out           (ready_out),
        .requested_delta_x   (requested_delta_x),
        .observer_probe_mask (observer_probe_mask),
        .lanes_out           (lanes_out),
        .lane_valid          (lane_valid),
        .actual_delta_x_out  (actual_delta_x_out),
        .actual_delta_p_out  (actual_delta_p_out),
        .quantum_state_out   (quantum_state_out)
    );

    // ------------------------------------------------------------------------
    // DUT RX (with registered recombined_data inside)
    // ------------------------------------------------------------------------
    heisenberg_packet_deserializer dut_rx (
        .clk           (clk),
        .rst_n         (rst_n),
        .lanes_in      (lanes_out),
        .lane_valid_in (lane_valid),
        .delta_x_in    (actual_delta_x_out),
        .delta_p_in    (actual_delta_p_out),
        .payload_out   (payload_out),
        .valid_out     (payload_valid_out)
    );

    // ------------------------------------------------------------------------
    // Types and constants
    // ------------------------------------------------------------------------
    typedef struct packed {
        int           id;
        logic [11:0]  payload;
        logic [3:0]   dx_req;
        logic [11:0]  obs_mask;
    } packet_t;

    localparam int NUM_DX = 6;
    const int dx_values   [NUM_DX] = '{1, 2, 3, 4, 6, 12};

    localparam int NUM_OBS = 5;
    const logic [11:0] obs_patterns [NUM_OBS] = '{
        12'h000,
        12'h001,
        12'h00F,
        12'h0FF,
        12'hFFF
    };

    typedef enum logic [1:0] {
        MODE_CLEAR   = 2'b00, // no obs, dp=1 ? expect data unchanged
        MODE_PARTIAL = 2'b01,
        MODE_MAXSCR  = 2'b10
    } mode_e;

    // ------------------------------------------------------------------------
    // Score + simple “coverage” counters
    // ------------------------------------------------------------------------
    int total_packets      = 0;
    int invariant_errors   = 0;
    int decode_mismatches  = 0;
    int test_id_counter    = 0;

    // dx coverage counters
    int cov_dx_1  = 0;
    int cov_dx_2  = 0;
    int cov_dx_3  = 0;
    int cov_dx_4  = 0;
    int cov_dx_6  = 0;
    int cov_dx_12 = 0;

    // observer pattern coverage counters
    int cov_obs_none  = 0;
    int cov_obs_1lane = 0;
    int cov_obs_4lane = 0;
    int cov_obs_8lane = 0;
    int cov_obs_all   = 0;

    // ------------------------------------------------------------------------
    // Helper functions
    // ------------------------------------------------------------------------
    function int obs_pattern_id(input logic [11:0] m);
        if      (m == 12'h000) return 0;
        else if (m == 12'h001) return 1;
        else if (m == 12'h00F) return 2;
        else if (m == 12'h0FF) return 3;
        else if (m == 12'hFFF) return 4;
        else                   return 5;
    endfunction

    function mode_e mode_from(input logic [11:0] m,
                              input logic [3:0]  dp);
        if (m == 12'h000 && dp == 4'd1)
            return MODE_CLEAR;
        else if (m == 12'hFFF)
            return MODE_MAXSCR;
        else
            return MODE_PARTIAL;
    endfunction

    // ------------------------------------------------------------------------
    // Reset
    // ------------------------------------------------------------------------
    task automatic apply_reset();
        rst_n               = 1'b0;
        payload_in          = '0;
        valid_in            = 1'b0;
        requested_delta_x   = 4'd12;
        observer_probe_mask = 12'h000;
        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (3) @(posedge clk);
    endtask

    // ------------------------------------------------------------------------
    // Send + check
    // ------------------------------------------------------------------------
    task automatic send_and_check(input packet_t p);
        int    k;
        mode_e expected_mode;
        bit    pass;
        int    obs_id;
        begin
            // drive inputs
            requested_delta_x   = p.dx_req[3:0];
            observer_probe_mask = p.obs_mask;
            payload_in          = p.payload;

            valid_in = 1'b1;
            @(posedge clk);
            valid_in = 1'b0;

            // wait for pipeline
            for (k = 0; k < 6; k++) @(posedge clk);

            total_packets++;

            expected_mode = mode_from(p.obs_mask, actual_delta_p_out);
            pass = 1'b1;

            // invariant check
            if (actual_delta_x_out != 0 && actual_delta_p_out != 0) begin
                int product = actual_delta_x_out * actual_delta_p_out;
                if (product != 12) begin
                    invariant_errors++;
                    pass = 1'b0;
                    $error("INV_ERR: T=%0t ID=%0d dx=%0d dp=%0d product=%0d (expected 12)",
                           $time, p.id, actual_delta_x_out, actual_delta_p_out, product);
                end
            end

            // data correctness check in CLEAR mode only
            if (expected_mode == MODE_CLEAR && payload_valid_out) begin
                if (payload_out !== p.payload) begin
                    decode_mismatches++;
                    pass = 1'b0;
                    $error("DATA_ERR: T=%0t ID=%0d CLEAR mismatch: IN=0x%03h OUT=0x%03h",
                           $time, p.id, p.payload, payload_out);
                end
            end

            // “coverage” counters
            case (actual_delta_x_out)
                1:  cov_dx_1++;
                2:  cov_dx_2++;
                3:  cov_dx_3++;
                4:  cov_dx_4++;
                6:  cov_dx_6++;
                12: cov_dx_12++;
                default: ;
            endcase

            obs_id = obs_pattern_id(p.obs_mask);
            case (obs_id)
                0: cov_obs_none++;
                1: cov_obs_1lane++;
                2: cov_obs_4lane++;
                3: cov_obs_8lane++;
                4: cov_obs_all++;
                default: ;
            endcase

            // detailed line for this case
            $display("CASE ID=%0d | IN=0x%03h | dx_req=%0d | OBS=0x%03h | dx_act=%0d | dp_act=%0d | OUT=0x%03h | OUT_V=%0b | MODE=%0d | %s",
                     p.id, p.payload, p.dx_req, p.obs_mask,
                     actual_delta_x_out, actual_delta_p_out,
                     payload_out, payload_valid_out,
                     expected_mode,
                     pass ? "PASS" : "FAIL");
        end
    endtask

    // ------------------------------------------------------------------------
    // Stimulus sweep
    // ------------------------------------------------------------------------
    task automatic run_all_cases();
        packet_t p;
        int i, j, k;
        logic [11:0] payload_vec [0:3];

        payload_vec[0] = 12'h000;
        payload_vec[1] = 12'hFFF;
        payload_vec[2] = 12'hA5A;
        payload_vec[3] = 12'h369;

        for (i = 0; i < NUM_DX; i++) begin
            for (j = 0; j < NUM_OBS; j++) begin
                for (k = 0; k < 4; k++) begin
                    test_id_counter++;
                    p.id       = test_id_counter;
                    p.payload  = payload_vec[k];
                    p.dx_req   = dx_values[i][3:0];
                    p.obs_mask = obs_patterns[j];
                    send_and_check(p);
                end
            end
        end
    endtask

    // ------------------------------------------------------------------------
    // Optional assertion for invariant (XSIM supports basic SVA)
    // ------------------------------------------------------------------------
    property heisenberg_invariant_p;
        @(posedge clk) disable iff (!rst_n)
        (actual_delta_x_out != 0 && actual_delta_p_out != 0) |->
        (actual_delta_x_out * actual_delta_p_out == 12);
    endproperty

    assert property (heisenberg_invariant_p)
        else $warning("ASSERT: invariant dx*dp violated at T=%0t", $time);

    // ------------------------------------------------------------------------
    // Main
    // ------------------------------------------------------------------------
    initial begin
        $display("\n============== tb_heisenberg START ==============\n");
        apply_reset();

        $display("Running dx/obs/payload sweep...\n");
        run_all_cases();

        $display("\n================ TEST SUMMARY ================");
        $display(" Total packets sent          : %0d", total_packets);
        $display(" Invariant violations        : %0d", invariant_errors);
        $display(" Data mismatches (CLEAR)     : %0d", decode_mismatches);
        $display(" dx coverage counts: dx1=%0d dx2=%0d dx3=%0d dx4=%0d dx6=%0d dx12=%0d",
                 cov_dx_1, cov_dx_2, cov_dx_3, cov_dx_4, cov_dx_6, cov_dx_12);
        $display(" obs coverage counts: none=%0d 1lane=%0d 4lane=%0d 8lane=%0d all=%0d",
                 cov_obs_none, cov_obs_1lane, cov_obs_4lane,
                 cov_obs_8lane, cov_obs_all);

        if (invariant_errors == 0 && decode_mismatches == 0)
            $display(" RESULT: PASS");
        else
            $display(" RESULT: FAIL");

        #50;
        $finish;
    end

endmodule



`timescale 1ns / 1ps

module convolution_engine (
    input clk,
    input rst,

    // --- Control Signals ---
    input start,
    output reg done,

    // --- Data Inputs ---
    // FIXED: Flattened input. 9 pixels * 16 bits = 144 bits total.
    // Pixel 0 is at bits [15:0], Pixel 1 at [31:16], etc.
    input [143:0] pixel_window_flat, 

    // --- Data Output ---
    output reg [32:0] result
);

    // --- FSM States ---
    localparam S_IDLE       = 3'd0;
    localparam S_RESET_MAC  = 3'd1;
    localparam S_COMPUTE    = 3'd2;
    localparam S_DONE       = 3'd3;

    reg [2:0] state, next_state;
    reg [3:0] count; 

    // --- Kernel Storage (Hardcoded 3x3 Kernel) ---
    reg [15:0] kernel [0:8];
    initial begin
        // Box Blur (All 1s)
        kernel[0] = 16'd1; kernel[1] = 16'd1; kernel[2] = 16'd1;
        kernel[3] = 16'd1; kernel[4] = 16'd1; kernel[5] = 16'd1;
        kernel[6] = 16'd1; kernel[7] = 16'd1; kernel[8] = 16'd1;
    end

    // --- MAC Connections ---
    wire        mac_rst;
    wire [15:0] mac_a_in;
    wire [15:0] mac_b_in;
    wire [32:0] mac_result_wire;

    // --- State Machine (Combinational) ---
    always @(*) begin
        next_state = state; 
        done = 1'b0;        

        case (state)
            S_IDLE:
                if (start) next_state = S_RESET_MAC;

            S_RESET_MAC:
                next_state = S_COMPUTE;

            S_COMPUTE:
                if (count == 8) next_state = S_DONE;

            S_DONE: begin  // <--- FIXED: Added begin
                done = 1'b1;
                next_state = S_IDLE;
            end            // <--- FIXED: Added end
            
            default:
                next_state = S_IDLE;
        endcase
    end

    // --- State Machine (Sequential) ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_IDLE;
            count <= 4'd0;
            result <= 33'd0;
        end else begin
            state <= next_state;

            if (state == S_RESET_MAC) 
                count <= 4'd0; 
            else if (state == S_COMPUTE) 
                count <= count + 1;

            if (state == S_DONE) 
                result <= mac_result_wire;
        end
    end

    // --- MUXing Logic ---
    assign mac_rst = (state == S_RESET_MAC);

    // FIXED: Extract the specific 16-bit pixel from the flattened vector
    // This takes the 16 bits starting at position (count * 16)
    assign mac_a_in = pixel_window_flat[(count * 16) +: 16];
    
    assign mac_b_in = kernel[count];

    // --- Instantiate Your MAC Unit ---
    mac_unit my_mac (
        .clk(clk),
        .rst(mac_rst),
        .A_in(mac_a_in),
        .B_in(mac_b_in),
        .MAC_Result(mac_result_wire)
    );

endmodule
`timescale 1ns / 1ps

module tb_convolution_engine;

    reg clk;
    reg rst;
    reg start;
    wire done;
    reg [143:0] pixel_test_vector; 
    wire [32:0] result;

    // Instantiate the engine
    convolution_engine DUT (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done),
        .pixel_window_flat(pixel_test_vector), 
        .result(result)
    );

    // Clock generator
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns Period
    end

    // --- DEBUG MONITORING ---
    // This block prints the status EVERY clock cycle so you can see the error
    always @(posedge clk) begin
        if (DUT.state == 2) begin // S_COMPUTE state
            $display("Time %0t | Count: %d | MAC Input A: %d | MAC Input B: %d | Current Accum: %d", 
                     $time, DUT.count, DUT.mac_a_in, DUT.mac_b_in, DUT.mac_result_wire);
        end
    end

    // Test sequence
    initial begin
        $dumpfile("debug_sim.vcd");
        $dumpvars(0, tb_convolution_engine);

        // 1. Initialize
        rst = 1;
        start = 0;
        
        // Pack 9 pixels (Value 10)
        pixel_test_vector = {
            16'd10, 16'd10, 16'd10,
            16'd10, 16'd10, 16'd10,
            16'd10, 16'd10, 16'd10
        };
        
        #20;
        rst = 0;
        #10;

        // 2. Start the engine
        $display("--- STARTING SIMULATION ---");
        start = 1;
        #10;
        start = 0;

        // 3. Wait for done, then sync to clock to ensure result is latched
        wait (done == 1);
        @(posedge clk); // Wait for the exact clock edge where result is saved
        #1;             // Wait 1ns for stability

        // 4. Check the result
        $display("------------------------------------------------");
        $display("FINAL RESULT: %d (Expected: 90)", result);
        $display("------------------------------------------------");

        if (result === 33'd90) begin
            $display("SUCCESS");
        end else if (result === 33'bx) begin
            $display("FAILURE: Result is 'X' (Undefined). Check your MAC Unit connections!");
        end else begin
            $display("FAILURE: Math error.");
        end

        #20;
        $finish;
    end

endmodule
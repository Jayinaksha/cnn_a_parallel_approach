`timescale 1ns / 1ps

module mac_unit_tb;

    // Signal Declaration (Testbench Regs/Wires)
    // Clock and Reset Signals
    
    reg clk;
    reg rst;
    
    //Data Inputs
    reg [15:0] A_in;
    reg [15:0] B_in;
    
    // Data output
    wire [32:0] MAC_Result;
    
    // Test Control Variables
    integer step;
    reg [32:0] expected_result;
    
    //clock Period definition
    parameter CLK_PERIOD = 10; // 10ns clock period (100 MHz frequency)
    
    // Instantiate the device Under Test
    mac_unit DUT (
        .clk(clk),
        .rst(rst),
        .A_in(A_in),
        .B_in(B_in),
        .MAC_Result(MAC_Result)
    );
    
    // Clock Generator
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end
    
    // Main Test Sequence
    initial begin
        //Initialize inputs
        rst = 1'b1;
        A_in = 16'h0000;
        B_in = 16'h0000;
        step = 0;
        expected_result = 33'h000000000;
        
        $dumpfile("mac_unit.vcd");
        $dumpvars(0, mac_unit_tb);
        
        $display("________________________________");
        $display("---------Starting MAC Unit Simulation (16-bit) -----------");
        $display("_________________________________");
        
        # (CLK_PERIOD * 2) rst = 1'b0;
        $display("Step %0d: De-asserted Reset. Accumulator should be 0.", step);
        step = step + 1;
        
        // --- Step 1: simple accumulation
        A_in = 16'd1;
        B_in = 16'd2;
        expected_result = 33'd2;
        #CLK_PERIOD;
        check_result();
        step = step + 1;
        
        //Sequential Accumulator (2+ 3 * 4)
        A_in = 16'd3;
        B_in = 16'd4;
        expected_result = 33'd14;
        #CLK_PERIOD;
        check_result();
        step = step + 1;
        
        // --- Large ADDITION
        A_in = 16'hFFFF;
        B_in = 16'd1;
        expected_result = 33'd65549;
        #CLK_PERIOD;
        check_result();
        step = step + 1;
        
        // Overflow check
        A_in = 16'hFFFF;
        B_in = 16'hFFFF;
        expected_result = 33'h000000FFFF000E;
        #CLK_PERIOD;
        check_result();
        step = step + 1;
        
        # (CLK_PERIOD * 2) rst = 1'b1;
        $display("_______________________________________");
        $display("-------Simulation Finished-------------");
        $finish;
    end
    
    // task to check resutls and report
    task check_result;
    begin
        #1;
        if(MAC_Result === expected_result) begin
            $display("SUCCESS (Step %0d): Accumulator = 0x%h. Matches expected 0x%h.",
            step, MAC_Result, expected_result);
        end
        else begin
            $display("!!! FAILURE (Step %0d) !!! Accumulator = 0x%h. Expected 0x%h.", 
                     step, MAC_Result, expected_result);
            $stop;
            end
        end 
    endtask
endmodule 
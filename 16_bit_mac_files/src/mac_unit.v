module mac_unit (
    input clk,
    input rst,
    
    input [15:0] A_in,
    input [15:0] B_in,
    
    output [32:0] MAC_Result
);
    wire [31:0] Product_out; // Multiplier output (16x16 = 32 bits)
    wire [32:0] Accum_adder_sum; // Sum output from the 33-bit CLA Adder
    wire [32:0] Accum_reg_out; // Previous Accumulator value (feedback)
    
    // Multiplier
    multiplier_wallace_tree Multiplier_Inst (
        .A(A_in),
        .B(B_in),
        .P(Product_out)
    );
    
    cla_adder_33bit Accumulation_Adder_Inst (
        .A(Accum_reg_out), //Previous Accumulator state (A)
        .B({1'b0, Product_out}),
        .Cin(1'b0),
        .Sum(Accum_adder_sum)
    );
    
    accumulator_register Accum_Inst (
        .clk(clk),
        .rst(rst),
        .Data_In(Accum_adder_sum),
        .Accum(Accum_reg_out)
    );
    
    assign MAC_Result = Accum_reg_out;

endmodule
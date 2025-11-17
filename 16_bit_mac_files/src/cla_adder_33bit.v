module cla_adder_33bit (
    input [32:0] A, B,
    input Cin,
    output [32:0] Sum
);

    // 33 bits = 8 blocks of 4 bits (32 bits) + 1 bit (LSB)
    wire [8:0] Carry_wire; // C[0] tp C[8] (8 carries out +1 final carry out)
    wire [32:0] P_sum; // Sum output from the full adders
    
    //Initial carry intpu
    assign Carry_wire[0] = Cin;
    
    //Instantiate 8x 4-bit CLA blocks (for bits [31:0])
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : CLA_BLOCKS
            // bLOCK START: 4*I, bLOCK END: 4*I + 3
            // COnnects the carry-out of block (i-1) to the carry-in of block (i)
            Carry_look_ahead_adder CLA_Inst (
                .A(A[4*i + 3 : 4*i]),
                .B(B[4*i + 3 : 4*i]),
                .Cin(Carry_wire[i]),
                .S(P_sum[4*i + 3 : 4*i]),
                .Cout(Carry_wire[i+1])
            );
        end
    endgenerate
    
    Full_adder Final_FA (
        .a(A[32]),
        .b(B[32]),
        .carry_in(Carry_wire[8]),
        .sum(Sum[32]),
        .carry_out()
    );
    
    assign Sum[31:0] = P_sum[31:0];
    
endmodule 
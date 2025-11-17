module Carry_look_ahead_adder (
    input [3:0] A, B,
    input Cin,
    output [3:0] S,
    output Cout

);

    wire [3:0] P; // Propagate: Pi = Ai ^ Bi
    wire [3:0] G; // Generate: Gi = Ai & Bi
    wire [4:0] C; // Carries C[0] is Cin, C[4] is Cout
    
    //Bit-level P and G
    assign P = A ^ B;
    assign G = A & B;
    
    // Initial Carry
    assign C[0] = Cin;
    
    // Parallel Carry Generation (C[i+1] = Gi | (Pi & Ci))
    // C1 = G0 | (P0 & C0)
    assign C[1] = G[0] | (P[0] & C[0]);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C[0]);
    assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & C[0]);
    assign C[4] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]) | (P[3] & P[2] & P[1] & P[0] & C[0]);
    
    //Final sum
    assign S = P ^ C[3:0];
    assign Cout = C[4];


endmodule
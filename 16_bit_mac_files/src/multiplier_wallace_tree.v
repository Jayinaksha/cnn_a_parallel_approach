module multiplier_wallace_tree (
    input [15:0] A,
    input [15:0] B,
    output [31:0] P
);
    
    reg [31:0] Sum_vec;
    reg [31:0] Carry_vec;
    reg [32:0] current_sum;
    integer k;
    
    wire [32:0] Final_Product_Sum;
    
    // Partial Product Generation (PPG) - Matrix of 16x16 bits
    wire PP_matrix [15:0] [15:0];
    wire [15:0] PP_row_vec [15:0];
    wire [31:0] PP_aligned [15:0];
    
    genvar i, j;
    generate
        for (i = 0; i < 16; i = i + 1) begin : PPG_ROWS
            for (j=0; j < 16; j = j + 1) begin : PPG_COLS
                assign PP_matrix[i][j] = A[i] & B[j];
            end
        end
    endgenerate
    
    generate
        for (i = 0; i < 16; i = i + 1) begin : VECTORIZE_PP
            // The row 'i' of PPs starts at bit position 'i'
            // [PP_matrix[i][15] ... PP_matrix[i][0] shifted left by i]
            assign PP_row_vec[i] = {
                PP_matrix[i][15], PP_matrix[i][14], PP_matrix[i][13], PP_matrix[i][12],
                PP_matrix[i][11], PP_matrix[i][10], PP_matrix[i][9], PP_matrix[i][8],
                PP_matrix[i][7], PP_matrix[i][6], PP_matrix[i][5], PP_matrix[i][4],
                PP_matrix[i][3], PP_matrix[i][2], PP_matrix[i][1], PP_matrix[i][0]
            };
        end
    endgenerate  
    
    generate
        for (i = 0; i < 16; i = i + 1) begin : ALIGNMENT_SHIFT
            assign PP_aligned[i] = { PP_row_vec[i], {i{1'b0}} };
        end
    endgenerate
    
    //Reduction Logic (The additive tree)
    always @(*) begin
        current_sum = 33'b0;
        
        //Sum all 16 partial products to force the adder tree structure
        for (k=0; k < 16; k = k + 1) begin
            current_sum = current_sum + {1'b0, PP_aligned[k]};
        end
        
        // The result of the reduction is the final sum
        
//        Sum_vec = current_sum[31:0];
//        Carry_vec = current_sum[32];
    end 
    
    assign P = current_sum[31:0];
//    cla_adder_33bit Final_Adder_Inst (
//        //Sum_vec and Carry_vec must be aligned correctly
//        .A({1'b0, Sum_vec}),
//        .B({1'b0, Carry_vec}),
//        .Cin(1'b0),
//        .Sum(Final_Product_Sum)
//    );
    
//    assign P = Final_Product_Sum[31:0];
      
endmodule 
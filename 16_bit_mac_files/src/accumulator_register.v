module accumulator_register (
    input clk,
    input rst,
    input [32:0] Data_In,
    output reg [32:0] Accum

);
        
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            Accum <= 33'b0;
        end 
        
        else begin
            Accum <= Data_In;
        end
    end
endmodule
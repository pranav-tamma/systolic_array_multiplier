`timescale 1ns/1ps
module testbench;
parameter r1 = 3, c1 = 3, r2 = 3, c2 = 3; // input matrixes dimensions (overwrite)
reg clk;
reg rst;

reg [7:0] a_matrix [0:r1-1][0:c1-1]; // input matrix A
reg [7:0] b_matrix [0:r2-1][0:c2-1]; // input matrix B

wire [15:0] results [0:r1-1][0:c2-1]; // output matrix C

integer i, j; // loop variables

always #5 clk = ~clk;

systolic_array #(.r1(r1), .c1(c1), .r2(r2), .c2(c2)) DUT (
    .clk(clk),
    .rst(rst),
    .a_matrix(a_matrix),
    .b_matrix(b_matrix),
    .results(results)

);

initial begin
    clk = 0;
    rst = 1;

    for(i=0; i<r1; i=i+1) begin
        for(j=0; j<c1; j=j+1) begin
            a_matrix[i][j] = i+j+1; // fill A with some values (can be changed to test different matrices)
        end 
    end


    for(i=0; i<r2; i=i+1) begin
        for(j=0; j<c2; j=j+1) begin
            b_matrix[i][j] = i+j+1; // fill B with some values (can be changed to test different matrices)
        end
    end

//a_matrix[0][1] = regs[1];
//a_matrix[0][2] = regs[2];

//a_matrix[1][0] = regs[3];
//a_matrix[1][1] = regs[4];
//a_matrix[1][2] = regs[5];

//b_matrix[0][0] = regs[6];
//b_matrix[0][1] = regs[7];

//b_matrix[1][0] = regs[8];
//b_matrix[1][1] = regs[9];

//b_matrix[2][0] = regs[10];
//b_matrix[2][1] = regs[11];

    #20;
    rst = 0;

    #25;   // wait until reset released (1st row col)

    #500;  // wait for the computation to complete


        $display("Result Matrix:");
        for(i=0; i<r1; i=i+1) begin
            for(j=0; j<c2; j=j+1) begin
                $write("%d", results[i][j]);
            end
            $write("\n");
        end


$finish;

end
endmodule
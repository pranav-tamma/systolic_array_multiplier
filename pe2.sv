module pe(clk, ain, bin, aout, bout, c, rst);
input [7:0] ain, bin;
input clk;
input rst;
output reg [7:0] aout, bout;
output reg [15:0] c;

always @(posedge clk)
begin
    if(rst)
    begin
        c <= 0;
        aout <= 0;
        bout <= 0;
    end

    else begin
        c <= c + aout*bout;
        aout <= ain;
        bout <= bin;
    end
end
endmodule


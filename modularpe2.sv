module systolic_array(a_matrix, b_matrix, clk, results, rst);
  parameter r1 = 3, c1 = 3, r2 = 3, c2 = 3; // input matrices dimensions

  input clk;
  input rst;

  input [7:0]  a_matrix [0:r1-1][0:c1-1]; // input matrix A
  input [7:0]  b_matrix [0:r2-1][0:c2-1]; // input matrix B 
  
  output wire [15:0] results [0:r1-1][0:c2-1]; // output matrix C

  reg [7:0]  aside_sched  [0:r1-1][0:c1+r1-2]; // input schedule matrix for A
  reg [7:0]  btop_sched  [0:c1+c2-2][0:c2-1]; // input schedule matrix for B

  wire   [7:0]  alink [0:r1-1][0:c2-1]; // links for A between PEs (horizontal)
  wire   [7:0]  blink [0:r1-1][0:c2-1]; // links for B between PEs (vertical)

  integer I, J, K; // loop variables for scheduling

  reg [15:0] cycle; // to keep track of the current cycle

  reg [7:0] aside [0:r1-1]; // to hold the left inputs for A
  reg [7:0] btop [0:c2-1]; // to hold the top inputs for B

  
// initializing schedule matrices with zeros
initial
   begin
    for(I=0;I<r1;I=I+1) begin
      for(J=0;J<c1+r1-1;J=J+1) begin
        aside_sched[I][J] = 0; // initialize schedule A with 0s
      end
    end

    for(K=0; K<c1+c2-1; K=K+1) begin
      for(J=0; J<c2; J=J+1) begin
        btop_sched[K][J] = 0; // initialize schedule B with 0s
      end
    end
    end

// create schedules for feeding A and B into the array
  
  always@(*)
  begin
    for(I=0; I<r1; I=I+1) begin
      for(K=0; K<c1; K=K+1) begin
        aside_sched[I][I+K] = a_matrix[I][K]; // schedule A: shift right every cycle
      end
    end
  end


  always@(*)
  begin
      for(J=0; J<c2; J=J+1) begin
        for(K=0; K<r2; K=K+1) begin
        btop_sched[J+K][J] = b_matrix[K][J]; // schedule B: shift down every cycle
      end
    end
  end

// initializing cycle count
  always@(posedge clk or posedge rst)
   begin
    if(rst) begin
     cycle<=0;
   end
     else begin
      if (cycle < c1 + r1 + c2 - 1 ) // run for enough cycles to complete computation
     cycle<=cycle+1;  
    else
     cycle<=cycle; // hold the cycle count after computation is done (more syntax issues resolved than practical purpose)
    end
   end

  // feeders for the left and top inputs to the array based on the schedules

  always@(*)
  begin
  for(I=0;I<r1;I=I+1) begin
    aside[I] = (cycle < c1 + r1 -1) ? aside_sched[I][cycle] : 0; // feed aside from schedule for the first c1+r1-1 cycles, then feed 0
  end
  end


  always@(*)
  begin
   for(J=0;J<c2;J=J+1) begin
    btop[J] = (cycle < c1 + c2 - 1) ? btop_sched[cycle][J] : 0; // feed btop from schedule for the first c1+c2-1 cycles, then feed 0
  end
  end

// instantiate the PEs in a 2D grid and connect them according to the systolic array architecture

  genvar i, j;
  generate
    for (i = 0; i < r1; i = i+1) begin : Row
      for (j = 0; j < c2; j = j+1) begin : Col
        pe PE (.clk(clk), .ain((j==0) ? aside[i] : alink[i][j-1]), .bin((i==0) ? btop[j] : blink[i-1][j]), .aout(alink[i][j]), .bout(blink[i][j]), .c(results[i][j]),.rst(rst)); // instantiate PE with appropriate inputs and outputs
      end
    end
  endgenerate 
endmodule
module synchronizer(D, Q, clk, rst);
  input D;
  input clk;
  input rst;  
  
  output Q;
   
  reg A1,A2;
  
  assign Q = A2;
  
  always@(posedge clk or posedge rst)
  begin
    if(rst)
	  A1 <= 0;
	else
	  A1 <= D;  
  end
  
  always@(posedge clk or posedge rst)
  begin
    if(rst)
	  A2 <= 0;
	else
	  A2 <= A1;  
  end

endmodule
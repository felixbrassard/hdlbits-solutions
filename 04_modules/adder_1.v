module top_module(
    input [31:0] a,
    input [31:0] b,
    output [31:0] sum
);
	wire c_outlow;
    
    add16 lo ( .a(a[15:0]),  .b(b[15:0]),  .cin(0), .sum(sum[15:0]),  .cout(c_outlow) );
    add16 hi ( .a(a[31:16]), .b(b[31:16]), .cin(c_outlow), .sum(sum[31:16]), .cout());
    
endmodule

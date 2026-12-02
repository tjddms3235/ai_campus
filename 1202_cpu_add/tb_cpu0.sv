module tb_cpu0();

	logic clk, rst;
	logic [31:0] out;


dedicated_cpu1 dut(.*);
	
	always #5 clk = ~clk;

	initial begin
		$fsdbDumpfile("wave.fsdb");
		$fsdbDumpvars(0,tb_cpu0);
	end
	initial begin
		clk = 0;
		rst =0;
		#10;
		rst =1;
		#10;
		rst=0;
		#450;
		$display("out = %d", out);
		$finish;
	end
endmodule

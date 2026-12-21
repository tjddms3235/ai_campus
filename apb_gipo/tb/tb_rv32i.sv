`timescale 1ns / 1ps

module tb_rv32i ();
    logic clk = 0, rst_n = 0;
    logic [7:0] gpi = 8'h00;
    wire  [7:0] gpo;

    rv32i_top dut (
        .clk  (clk),
        .rst_n(rst_n),
        .gpi  (gpi),
        .gpo  (gpo)
    );

    always #5 clk = ~clk;

    `ifdef VCS
            initial begin
                    $fsdbDumpfile("wave.fsdb");
                    $fsdbDumpvars(0,tb_rv32i);
            end
    `endif


    initial begin
        #10;
        rst_n = 1;

        #25000;
        $finish;
    end

endmodule

`timescale 1ns / 1ps

module rv32i_datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic        rf_we,
    input  logic [ 9:0] alu_control,
    output logic [31:0] pc
);

    logic [31:0] RD1, RD2, alu_result;

    register_file U_REG_FILE (
        .clk  (clk),
        .rf_we(rf_we),         //register file write enable
        .RA1  (instr[19:15]),  //register sourece address :rs1
        .RA2  (instr[24:20]),  //register sourece address :rs2
        .WA   (instr[11:7]),   //register destination address :rd
        .WD   (alu_result),    //write back data from alu
        .RD1  (RD1),           //output rs1 data
        .RD2  (RD2)            //ouput rs2 data
    );

    alu U_ALU (
        .in1        (RD1),
        .in2        (RD2),
        .alu_control(alu_control),
        .alu_result (alu_result)
    );
    program_counter U_PC (
        .clk(clk),
        .rst(rst),
        .pc (pc)    //program counter
    );


endmodule

module register_file (
    input  logic        clk,
    input  logic        rf_we,  //register file write enable
    input  logic [ 4:0] RA1,    //register sourece address :rs1
    input  logic [ 4:0] RA2,    //register sourece address :rs2
    input  logic [ 4:0] WA,     //register destination address :rd
    input  logic [31:0] WD,
    output logic [31:0] RD1,    //output rs1 data
    output logic [31:0] RD2     //ouput rs2 data
);

    logic [31:0] register_file[0:31];
    //to initial for testbench 
    //int register z1~z31 :write 1~31
    integer i;
    initial begin //initialize register file
        
        for (i = 1; i < 32; i++) begin
            register_file[i] = i;
        end
    end

    always_ff @(posedge clk) begin
        if (rf_we) begin
            register_file[WA] <= WD;
        end
    end

    //output combinational
    assign RD1 = (RA1==0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2==0) ? 32'd0 : register_file[RA2];
endmodule

module alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [ 9:0] alu_control,
    output logic [31:0] alu_result
);

    always_comb begin
        alu_result = 32'd0;
        case (alu_control)
            //fun3 :fun7
            //ADD
            10'b000_000_0000: begin
                alu_result = in1 + in2;
            end
            //SUB
            10'b000_010_0000: begin
                alu_result = in1 - in2;
            end
            //XOR
            10'b100_000_0000: begin
                alu_result = in1 ^ in2;
            end
            //OR
            10'b110_000_0000: begin
                alu_result = in1 | in2;
            end
            //AND
            10'b111_000_0000: begin
                alu_result = in1 & in2;
            end
            //SLL :SHIFT LEFT
            10'b001_000_0000: begin
                alu_result = in1 << in2[4:0];
            end
            //SRL :SHIFT RIGHT
            10'b101_000_0000: begin
                alu_result = in1 >> in2[4:0];
            end
            //SRA :SHIFT RIGHT ARITHMETIC : msb_extned
            10'b101_010_0000: begin
                alu_result = $signed(in1) >>> in2[4:0];
            end
            //SLT :SET LESS THAN (signed)
            10'b010_000_0000: begin
                alu_result = ($signed(in1) < $signed(in2)) ? 32'd1 : 32'd0;
            end
            //SLTU :SET LESS THAN UNSIGNED : zero extend
            10'b011_000_0000: begin
                alu_result = (in1 < in2) ? 32'd1 : 32'd0;
            end

        endcase
    end
endmodule

//program counter logic
module program_counter (
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] pc
);

    logic [31:0] pc_next;

    pc_alu U_PC_ALU (
        .in2(pc),
        .in1(32'd4),
        .pc_result(pc_next)
    );
    register_pc U_PC (
        .clk (clk),
        .rst (rst),
        .pc_d(pc_next),
        .pc_q(pc)
    );



endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] pc_d,
    output logic [31:0] pc_q
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst) pc_q <= 32'd0;
        else pc_q <= pc_d;
    end
endmodule

module pc_alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    output logic [31:0] pc_result
);
    assign pc_result = in1 + in2;

endmodule

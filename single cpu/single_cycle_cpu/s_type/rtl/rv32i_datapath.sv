`timescale 1ns / 1ps
import rv32i_pkg::*;

module rv32i_datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic        rf_we,
    input  logic        alusrc,
    input  logic [ 3:0] alu_control,
    output logic [31:0] daddr,
    output logic [31:0] dwdata,
    output logic [31:0] pc
);


    logic [31:0] RD1, RD2;
    logic [31:0] alu_result, imm_ext, alusrc_mux;

    rtype_e rtype_dbg;
    assign rtype_dbg = rtype_e'(alu_control);


    //datapath to data memory
    assign daddr = alu_result;
    assign dwdata = RD2;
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

    imm_extends U_IMM_EXT (
        .instr  (instr),
        .imm_ext(imm_ext)
    );

    mux_2z1 U_MUX_2X1 (
        .sel(alusrc),
        .in0(RD2),
        .in1(imm_ext),
        .mux_out(alusrc_mux)
    );
    alu U_ALU (
        .in1        (RD1),
        .in2        (alusrc_mux),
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
    initial begin  //initialize register file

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
    assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];
endmodule

module alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [ 3:0] alu_control,
    output logic [31:0] alu_result
);

    always_comb begin
        alu_result = 32'd0;
        case (alu_control)
            //funct7[5], funct3
            //ADD
            ADD: begin
                alu_result = in1 + in2;
            end
            //SUB
            SUB: begin
                alu_result = in1 - in2;
            end
            //XOR
            XOR: begin
                alu_result = in1 ^ in2;
            end
            //OR
            OR: begin
                alu_result = in1 | in2;
            end
            //AND
            AND: begin
                alu_result = in1 & in2;
            end
            //SLL : SHIFT LEFT
            SLL: begin
                alu_result = in1 << in2[4:0];
            end
            //SRL : SHIFT RIGHT
            SRL: begin
                alu_result = in1 >> in2[4:0];
            end
            //SRA : SHIFT RIGHT ARITHMETIC : msb_extned
            SRA: begin
                alu_result = $signed(in1) >>> in2[4:0];
            end
            //SLT : SET LESS THAN (signed)
            SLT: begin
                alu_result = ($signed(in1) < $signed(in2)) ? 32'd1 : 32'd0;
            end
            //SLTU : SET LESS THAN UNSIGNED : zero extend
            SLTU: begin
                alu_result = (in1 < in2) ? 32'd1 : 32'd0;
            end

        endcase
    end
endmodule

module imm_extends (
    input  logic [31:0] instr,
    output logic [31:0] imm_ext
);


    always_comb begin
        imm_ext = 32'd0;
        case (instr[6:0])
            OP_STYPE: begin
                imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
        endcase
    end

endmodule

module mux_2z1 (
    input  logic        sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    output logic [31:0] mux_out
);
    assign mux_out = (sel) ? in1 : in0;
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

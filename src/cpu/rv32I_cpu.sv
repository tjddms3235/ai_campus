`timescale 1ns / 1ps



module rv32I_cpu(
    input clk,
    input rst,
    input [31:0] instr,
    output [31:0] instr_addr
    );

    logic rf_we;
    logic [9:0] alu_control;

    rv32i_conrtol_unit U_RV32I_CONTROL_UNIT(
    .opcode(instr[6:0]),
    .funct3(instr[14:12]),
    .funct7(instr[31:25]),
    .*
    //.rf_we(),//register file write enable
    //.alu_control() //alu control
    );
rv32i_datapath U_RV32I_DATA_PATH(
    .clk(clk),
    .rst(rst),
    .instr(instr),
    .pc(instr_addr),
    .*
    //.rf_we(),
    //.alu_control()
);
endmodule

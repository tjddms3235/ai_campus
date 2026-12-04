`timescale 1ns / 1ps

package rv32i_pkg;
    `define SIM_DEBUG
    //opcode 
    typedef enum logic [6:0] {
        OP_RTYPE   = 7'b011_0011,
        OP_BTYPE   = 7'b110_0011,
        OP_STYPE   = 7'b010_0011,
        OP_IL_TYPE = 7'b000_0011,
        OP_ITYPE   = 7'b001_0011
    } opcode_e;
    //r-type
    typedef enum logic [3:0] {
        ADD  = 4'b0_000,
        SUB  = 4'b1_000,
        XOR  = 4'b0_100,
        OR   = 4'b0_110,
        AND  = 4'b0_111,
        SLL  = 4'b0_001,
        SRL  = 4'b0_101,
        SRA  = 4'b1_101,
        SLT  = 4'b0_010,
        SLTU = 4'b0_011
    } rtype_e;

    // s-type
    typedef enum logic [2:0] {
        SB = 3'b000,
        SH = 3'b001,
        SW = 3'b010
    } stype_e;
endpackage


module rv32I_cpu
    import rv32i_pkg::*;
(

    input               clk,
    input               rst,
    input  logic [31:0] instr,
    output logic [31:0] instr_addr,

    output logic        dwe,
    output logic [ 2:0] itype
    output logic [31:0] daddr,
    output logic [31:0] dwdata,
);

    logic       rf_we;
    logic       alusrc;
    logic [3:0] alu_control;

    rv32i_conrtol_unit U_RV32I_CONTROL_UNIT (
        .opcode     (instr[6:0]),
        .funct3     (instr[14:12]),
        .funct7     (instr[31:25]),
        .rf_we      (rf_we),
        .alusrc     (alusrc),
        .alu_control(alu_control),
        .itype      (itype),
        .dwe        (dwe)
    );
    rv32i_datapath U_RV32I_DATA_PATH (
        .clk        (clk),
        .rst        (rst),
        .instr      (instr),
        .rf_we      (rf_we),
        .alusrc     (alusrc),
        .alu_control(alu_control),
        .daddr      (daddr),
        .dwdata     (dwdata),
        .pc         (instr_addr)
    );
endmodule

`timescale 1ns / 1ps

module instruction_mem (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:127];
//adder logic [31:0] instr_rom[0:63];
    initial begin
			`ifdef SIM_DEBUG
			// for testbench stimulus
        // instruction
        // R-type
        // x7 = x5 + x6
        // funct7 :  rs2 :  rs1 :funct3: rd  :opcode
        // 0000000, 00110, 00101, 000, 00111, 0110011
        instr_rom[0] = 32'h006283b3;
        // X8 = X5 - X6
        // 0100000 : 00110 : 00101 : 000 : 01000 : 0110011
        instr_rom[1] = 32'h40628433;
        // X9 = X2 ^ X8
        // 0000000 : 01000 : 00010 : 100 : 01001 : 0110011
        instr_rom[2] = 32'h008144B3;
        // X10 = X1 << X31
        instr_rom[3] = 32'h01f09533;
        // X11 = X10 >>> X4
        instr_rom[4] = 32'h404555B3;
        // X12 = X4 >>> X2
        instr_rom[5] = 32'h40225633;

        // Stype
        // M[x3 + 9] = x11, mem addr : 12
        instr_rom[6] = 32'h00b1a4a3;

        //Itype
        //imm : 0000_0000_1001 rs1: 00011 funct3: 010 rd:01100 opcode : 0010011
        instr_rom[7] = 32'h0091A603;

				//U type
				//LUI : x14, (0x1234_5000)
				instr_rom[8] = 32'h1234_5737;
				//AUIPC : x15, 131073 (0x1234_5000)
				instr_rom[9] = 32'h2000_1797;

				//J type
				//JAL: x1(pc=4),8  : pc-> pc+8
				instr_rom[10]  = 32'h0080_00ef;

				//NOP : ADDI X0,X0,0
				instr_rom[11] = 32'h0000_0013; //jump
				instr_rom[12] = 32'h0000_0013; //run

				//Btype
				//BEQ: if(x4==x3) imm = -8;
				instr_rom[13] = 32'hfe320ce3;
				//BNE :if(x4 !=3) imm= -12;
				instr_rom[14] = 32'hfe321ae3;
				`endif
				`ifdef SIM_ROM
					$readmemh("./rtl/rv32i_instr.rom",instr_rom);
				`endif
			end

    assign instr = instr_rom[instr_addr[31:2]];

endmodule

`timescale 1ns / 1ps

module instruction_mem(
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
    );

    logic [31:0] instr_rom [0:15];
    
    initial begin
        //for testbench stimulus
        //instruction
        //R-type
        //funct7  : rs2 : rs1  :funct3: rd  :  opcode
        // 0000000,00110, 00101, 000,  00111, 0110011
        instr_rom[0] = 32'h006283b3; //add x7, x5, x6
        //x8 = x5- x6
        //0100000: 00110 : 00101 : 000 : 01000 : 0110011
        instr_rom[1] = 32'h40628433; //sub x8, x5, x6 
        //x9 = x2 ^ x8
        //0000000: 01000 : 00010 : 100 :01001 : 0110011
        instr_rom[2] = 32'h008144b3; //xor x9, x2, x8
        //x10 = x2 | x8
        //0000000: 01000 : 00010 : 110 :01010 : 0110011
        instr_rom[3] = 32'h00816533; //or x10, x2, x8
        //x11 = x2 & x8
        //0000000: 01000 : 00010 : 111 :01011 : 0110011
        instr_rom[4] = 32'h008175b3;
        //x12 = x1 >> x31 max shift 31 
        //0000000:  : :0110011
        //instr_rom[5] = 32'h;


 
    end

    assign instr = instr_rom[instr_addr[31:2]];
endmodule

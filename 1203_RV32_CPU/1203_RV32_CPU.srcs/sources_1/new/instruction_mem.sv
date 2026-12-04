`timescale 1ns / 1ps

module instruction_mem (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:15];

    initial begin
        //for testbench stimulus
        //instruction
        //R-type
        
        //funct7  : rs2 : rs1  :funct3: rd  :  opcode
        // 0000000,00110, 00101, 000,  00111, 0110011
        instr_rom[0]  = 32'h006283b3;  //add x7, x5, x6
        
        //x8 = x5- x6
        //0100000: 00110 : 00101 : 000 : 01000 : 0110011
        instr_rom[1]  = 32'h40628433;  //sub x8, x5, x6 
        
        //x9 = x2 ^ x8
        //0000000: 01000 : 00010 : 100 :01001 : 0110011
        instr_rom[2]  = 32'h008144b3;  //xor x9, x2, x8
        
        //x10 = x2 | x8
        //0000000: 01000 : 00010 : 110 :01010 : 0110011
        instr_rom[3]  = 32'h00816533;  //or x10, x2, x8
        
        //x11 = x2 & x8
        //0000000: 01000 : 00010 : 111 :01011 : 0110011
        instr_rom[4]  = 32'h008175b3;
        
        //x12 = x1 << x31
        //0000000 : 11111 : 00001 : 001 : 01100 : 0110011
        instr_rom[5]  = 32'h01f09633;  //sll x12, x1, x31

        //x13 = x2 << x31
        //0000000 : 11111 : 00010 : 001 : 01101 : 0110011
        instr_rom[6]  = 32'h01f116b3;  //sll x13, x2, x31

        //x14 = x1 << x8
        //0000000 : 01000 : 00001 : 001 : 01110 : 0110011
        instr_rom[7]  = 32'h00809733;  //sll x14, x1, x8

        //x15 = x8 >> x1
        //0000000 : 00001 : 01000 : 101 : 01111 : 0110011
        instr_rom[8]  = 32'h001457b3;  //srl x15, x8, x1

        //x16 = $signed(x8) >>> x1
        //0100000 : 00001 : 01000 : 101 : 10000 : 0110011
        instr_rom[9]  = 32'h40145833;  //sra x16, x8, x1

        //x17 = $signed(x12) >>> x31
        //0100000 : 11111 : 01100 : 101 : 10001 : 0110011
        instr_rom[10] = 32'h41f658b3;  //sra x17, x12, x31

        //x18 = ($signed(x8) < $signed(x1))
        //0000000 : 00001 : 01000 : 010 : 10010 : 0110011
        instr_rom[11] = 32'h00142933;  //slt x18, x8, x1

        //x19 = ($unsigned(x8) < $unsigned(x1))
        //0000000 : 00001 : 01000 : 011 : 10011 : 0110011
        instr_rom[12] = 32'h001439b3;  //sltu x19, x8, x1

        //x20 = ($signed(x8) < $signed(x8))
        //0000000 : 01000 : 01000 : 010 : 10100 : 0110011
        instr_rom[13] = 32'h00842a33;  //slt x20, x8, x8

        //x21 = ($unsigned(x8) < $unsigned(x8))
        //0000000 : 01000 : 01000 : 011 : 10101 : 0110011
        instr_rom[14] = 32'h00843ab3;  //sltu x21, x8, x8        

    end

    assign instr = instr_rom[instr_addr[31:2]];
endmodule

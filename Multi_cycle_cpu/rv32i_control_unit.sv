`timescale 1ns / 1ps
//`include "./pkg/rv32i_pkg.sv"
module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic			 clk,
		input  logic			 rst,
		input  logic [6:0] opcode,
		input  logic [2:0] funct3,
		input  logic [6:0] funct7,
		output logic	     pc_en,
		output logic       rf_we,        // register file write enable
		output logic			 branch,       // btype control to datapath
    output logic       jal,          //jar(jump and link)
    output logic       jalr,         //jalr(jump and link register)
		output logic       alusrc,       // control to alu source2 mux
    output logic [3:0] alu_control,  // alu control
    output logic [2:0] wbsrc,        // to wv mux at datapath
    output logic [2:0] itype,        // data memory command for Stype, Ltype
    output logic       dwe           // data memory write enable
);

`ifdef SIM_DEBUG
    opcode_e opcode_dbg;
    rtype_e  rtype_dbg;
    stype_e  stype_dbg;
    iltype_e iltype_dbg;
		btype_e  btype_dbg;

    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg = rtype_e'(alu_control);
    assign stype_dbg = stype_e'(funct3);
    assign iltype_dbg = iltype_e'(funct3);
    assign btype_dbg = btype_e'(funct3);

`endif

`ifdef SIGNAL_DEBUG
    opcode_e opcode_dbg;
    rtype_e  rtype_dbg;
    stype_e  stype_dbg;
    iltype_e iltype_dbg;
		btype_e  btype_dbg;

    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg = rtype_e'(alu_control);
    assign stype_dbg = stype_e'(funct3);
    assign iltype_dbg = iltype_e'(funct3);
    assign btype_dbg = btype_e'(funct3);

`endif


		state_e c_state, n_state;


		always_ff@(posedge clk, posedge rst) begin
			if(rst)  begin
				c_state <= FETCH;
			end else begin
				c_state  <= n_state;
			end
		end

		//next state
		always_comb begin
			n_state = c_state;
			case (c_state)
				FETCH   : n_state = DECODE;
				DECODE  : n_state = EXECUTE;
				EXECUTE : begin
              		if ((opcode == OP_STYPE)||(opcode == OP_ILTYPE)) n_state = MEM;
					else n_state			=	FETCH;
				end
				MEM 	 : begin
				 	if(opcode == OP_ILTYPE) n_state= WB;
					else	n_state =	FETCH;
				end	
				WB       : n_state			= FETCH;
			endcase
		end

		//output
		always_comb begin				
				pc_en				= 1'b0;
				rf_we       = 1'b0;
				branch      = 1'b0;
				jal         = 1'b0;
				jalr        = 1'b0;
				alusrc      = 1'b0;
				alu_control = 4'b0_000;  // default : funct7[5],funct3 : ADD
				itype       = 3'b000;
				wbsrc       = 3'b000;
				dwe         = 1'b0;

				case(c_state)
					FETCH  :begin
						pc_en		= 1'b1;
						rf_we       = 1'b0;
						branch      = 1'b0;
						jal         = 1'b0;
						jalr        = 1'b0;
						alusrc      = 1'b0;
						alu_control = 4'b0_000;  // default : funct7[5],funct3 : ADD
						itype       = 3'b000;
						wbsrc       = 3'b000;
						dwe         = 1'b0;
					end

					DECODE :begin
						pc_en		= 1'b0;
					end
					
					EXECUTE :begin
						pc_en		= 1'b0;
						dwe         = 1'b0;
						case (opcode)
        			    OP_RTYPE: begin  // R-type
        			        rf_we       = 1'b1;
							branch      = 1'b0;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b0;
        			        alu_control = {funct7[5], funct3};
        			        wbsrc       = 3'b000;
        			        itype       = 3'b000;
        			    
        			    end
        			    OP_STYPE: begin  // S-type
        			        rf_we       = 1'b0;
							branch      = 1'b0;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b1;
        			        alu_control = ADD;
        			        wbsrc       = 3'b000;
        			        itype       = funct3;  // SB, SH, SW
        			       
        			    end
        			    OP_ILTYPE: begin  // IL-type
        			        rf_we       = 1'b0;
											branch      = 1'b0;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;                alusrc      = 1'b1;
        			        alu_control = ADD;
        			        wbsrc       = 3'b001;
        			        itype       = funct3;  // LB, LBU, LH, LHU, LW
        			       
        			    end
        			   OP_ITYPE: begin  // I-type
        			        rf_we       = 1'b1;
											branch      = 1'b0;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b1; //SELECT imm ext
        			        if (funct3 != 3'b101) alu_control = {1'b0, funct3};
        			        else                alu_control = {funct7[5], funct3};
        			        wbsrc       = 3'b000;
        			        itype       = funct3;  // LB, LBU, LH, LHU, LW
        			        
        			    end
        			   OP_BTYPE: begin  // B-type
        			        rf_we       = 1'b0;
											branch      = 1'b1;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b0; //SELECT imm ext
        			        alu_control = {1'b0, funct3};
        			        wbsrc       = 3'b000;
        			        itype       = 3'b000;
        			        
        			    end
        			   OP_ULTYPE: begin  // UL-type
        			        rf_we       = 1'b1;
											branch      = 1'b0;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b0; //SELECT imm ext
        			        alu_control = ADD;
        			        wbsrc       = 3'b010;
        			        itype       = 3'b000;
        			        
        			    end
        			   OP_UATYPE: begin  // UA-type
        			        rf_we       = 1'b1;
											branch      = 1'b0;
        			        jal         = 1'b0;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b0; //SELECT imm ext
        			        alu_control = ADD;
        			        wbsrc       = 3'b011;
        			        itype       = 3'b000;
        			       
        			    end
        			    OP_JTYPE: begin  // UA-type
        			        rf_we       = 1'b1;
											branch      = 1'b0;
        			        jal         = 1'b1;
        			        jalr        = 1'b0;
        			        alusrc      = 1'b0; //SELECT imm ext
        			        alu_control = ADD;
        			        wbsrc       = 3'b100; //jal, jalr: rd :pc+4
        			        itype       = 3'b000;
        			        
        			    end
        			    OP_JLTYPE: begin  // UA-type
        			        rf_we       = 1'b1;
											branch      = 1'b0;
        			        jal         = 1'b1;
        			        jalr        = 1'b1;
        			        alusrc      = 1'b0; //SELECT imm ext
        			        alu_control = ADD;
        			        wbsrc       = 3'b100; //jal, jalr: rd :pc+4
        			        itype       = 3'b000;
        			      
        			    end
        			endcase
					end //execute end

					MEM		 :begin
						pc_en		= 1'b0;
						rf_we       = 1'b0;
						branch      = 1'b0;
						jal         = 1'b0;
						jalr        = 1'b0;
						alusrc      = 1'b0;
						alu_control = 4'b0_000;  // default : funct7[5],funct3 : ADD
						itype       = funct3;
						wbsrc       = 3'b000;
						if(opcode== OP_STYPE) dwe = 1'b1;
						else					  			dwe = 1'b0;//op_iltype
					end
					WB		 :begin
						pc_en		= 1'b0;
						rf_we       = 1'b1;
						branch      = 1'b0;
						jal         = 1'b0;
						jalr        = 1'b0;
						alusrc      = 1'b0;
						alu_control = 4'b0_000;  // default : funct7[5],funct3 : ADD
						itype       = funct3;
						wbsrc       = 3'b001;
						dwe         = 1'b0;
					end

				endcase
		end

endmodule

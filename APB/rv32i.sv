`timescale 1ns / 1ps

module rv32i_top(
    input clk,
    input rst_n
);

	logic [31:0] instr, instr_addr;
	//logic        dwe;
	logic [ 2:0] itype;
	logic [31:0] addr;
	logic [31:0] wdata;
	logic [31:0] rdata;

	// APB BUS SIGNAL
	 logic [31:0] PADDR;		// to completer
	 logic [ 5:0] PSELx;		// to select completer
	 logic				PENABLE;	// APB enable
	 logic        PWRITE;		// write enable
	 logic [31:0]	PWDATA;		// from CPU
	 logic [ 5:0] PREADY;		// from completer
	 logic [31:0] PRDATA;		// from APB data ram

	// from / to CPU
	 logic        wreq;			// write transfer
	 logic        rreq;			// read transfer
	 logic        READY;		// to CPU

    rv32i_cpu U_RV32I_CPU (.*);
    instruction_mem U_INSTR_ROM (.*);
   // data_mem U_DATA_MEM(.*);

	apb_requester U_APB_REQ(
		.PCLK(clk),
		.PRESETn(rst_n),

		// APB REQUESTER
		 .*,
		 .PSELx(PSELx),		// to select completer
		 .PREADY(PREADY),				// from completer
		 .PRDATA0(PRDATA0),
		 .PRDATA1(),
		 .PRDATA2(),
		 .PRDATA3(),
		 .PRDATA4(),
		 .PRDATA5()
		);

			apb_data_mem U_APB_DATA_MEM(
				.PCLK	 (clk),
				.PADDR (PADDR[23:0]),
				.PSEL	 (PSELx[0]),			// from requester
				.PREADY(PREADY[0]),
				.PRDATA(PRDATA0),
				.*
);
endmodule

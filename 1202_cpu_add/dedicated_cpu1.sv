module dedicated_cpu1(
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] out
);

    logic asrc_sel, aload, out_sel;
		logic sum_src_sel, sload,alu_src_sel;
    logic lt;

    control_unit U_CONTROL_UNIT(.*);
    data_pass    U_DATA_PASS(.*);

endmodule


module control_unit(
    input		logic        clk,
    input		logic        rst,
    input		logic        lt,

    output	logic        asrc_sel,
    output	logic        aload,
    
		output	logic        out_sel,
		
		output  logic        sum_src_sel,
    output  logic        sload,
    output  logic        alu_src_sel
);

    typedef enum logic [2:0] {S1,S2,S3,S4,S5} state_e;
    state_e c_state, n_state;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) c_state <= S1;
        else     c_state <= n_state;
    end

    always_comb begin
        n_state  = c_state;
        asrc_sel = 0;
        aload    = 0;

				out_sel  = 0;

				sum_src_sel = 0;
				sload			  = 0;
				alu_src_sel = 0;

        case(c_state)

            S1: begin //int a=0
                asrc_sel		= 1'b0;
                aload			  = 1'b1;
								sum_src_sel = 1'b0;
								sload			  = 1'b1;
								alu_src_sel = 1'b0;
                out_sel			=	1'b0;
                n_state  = S2;
            end

            S2: begin //while(a<10)
                asrc_sel		= 1'b0;
                aload			  = 1'b0;
								sum_src_sel = 1'b0;
								sload			  = 1'b0;
								alu_src_sel = 1'b0;
                out_sel			=	1'b0;
                if (lt)
                    n_state = S3;
                else
                    n_state = S5;
            end

            S3: begin //a = a+1
                asrc_sel		= 1'b1;
                aload			  = 1'b1;
								sum_src_sel = 1'b0;
								sload			  = 1'b0;
								alu_src_sel = 1'b0;
                out_sel			=	1'b0;
                n_state  = S4;
            end

            S4: begin //sum
                asrc_sel		= 1'b0;
                aload			  = 1'b0;
								sum_src_sel = 1'b1;
								sload			  = 1'b1;
								alu_src_sel = 1'b1;
                out_sel			=	1'b0;
                n_state  = S2;
            end


            S5: begin //out
                asrc_sel		= 1'b0;
                aload			  = 1'b0;
								sum_src_sel = 1'b0;
								sload			  = 1'b0;
								alu_src_sel = 1'b0;
                out_sel			=	1'b1;
                n_state  = S5;
            end
        endcase
    end

endmodule


module data_pass(
    input  logic        clk,
    input  logic        rst,
    input  logic        asrc_sel,
    input  logic        aload,

    input  logic        out_sel,

		input  logic        sum_src_sel,
    input  logic        sload,
    input  logic        alu_src_sel,

		output logic        lt,
    output logic [31:0] out

);

    logic [31:0] alu_result, asrc_mux, areg_q;
		logic [31:0] sum_result, sum_mux, sum_q, alu_mux;


		assign out = (out_sel) ? sum_q : 32'hz;


    mux_2x1 u_mux(
        .*,
        .in0(32'd0),
        .in1(alu_result),
        .mux_out(asrc_mux)
    );

    reg_a u_reg(
        .*,
        .d(asrc_mux),
        .q(areg_q)
    );

		lt10_comp u_lt10(
        .a(areg_q),
				.b(32'd10),
        .lt(lt)
    );

    alu u_alu(
        .a(areg_q),
        .b(alu_mux),
        .alu_result(alu_result)
    );


    mux_2x1 u_sum_mux(
        .asrc_sel(sum_src_sel),
        .in0(32'd0),
        .in1(alu_result),
        .mux_out(sum_mux)
    );

		reg_a u_sum_reg(
				.*,
				.aload(sload),
        .d(sum_mux),
        .q(sum_q)
    );

    mux_2x1 u_alu_src_mux(
        .asrc_sel(alu_src_sel),
        .in0(32'd1),
        .in1(sum_q),
        .mux_out(alu_mux)
    );
endmodule

module mux_2x1(

    input  logic        asrc_sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    output logic [31:0] mux_out
);

    assign mux_out = (asrc_sel) ? in1 : in0;

endmodule


module reg_a(
    input  logic        clk,
    input  logic        rst,
    input  logic        aload,
    input  logic [31:0] d,
    output logic [31:0] q
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst)
            q <= '0;
        else begin
            if (aload)
                q <= d;
        end
    end

endmodule


module lt10_comp(
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic        lt //brench
);

    assign lt = (a < b);

endmodule


module alu(
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] alu_result
);

    assign alu_result = a + b;

endmodule

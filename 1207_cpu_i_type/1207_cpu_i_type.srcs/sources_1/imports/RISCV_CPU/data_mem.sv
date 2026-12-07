`timescale 1ns / 1ps
module data_mem #(
    parameter DEPTH = 256
) (
    input  logic        clk,
    input  logic        dwe,
    input  logic [ 2:0] itype,
    input  logic [31:0] daddr,
    input  logic [31:0] dwdata,
    output logic [31:0] drdata
);

    logic [7:0] data_ram[0:(DEPTH-1)];

    // store
    always_ff @(posedge clk) begin
        if (dwe) begin
            case (itype)
                3'b000: begin  // SB
                    data_ram[daddr] <= dwdata[7:0];
                end
                3'b001: begin  // SH
                    data_ram[daddr+1] <= dwdata[15:8];
                    data_ram[daddr]   <= dwdata[7:0];
                end
                3'b010: begin  // SW
                    data_ram[daddr+3] <= dwdata[31:24];
                    data_ram[daddr+2] <= dwdata[23:16];
                    data_ram[daddr+1] <= dwdata[15:8];
                    data_ram[daddr]   <= dwdata[7:0];
                end
            endcase
        end
    end

    // load
    always_comb begin
        case (itype)
            // LB : Load Byte
            3'b000: begin
                drdata = {{24{data_ram[daddr][7]}}, data_ram[daddr]};
            end

            // LH : Load Halfword
            3'b001: begin
                drdata = {
                    {16{data_ram[daddr+1][7]}},
                    data_ram[daddr+1],
                    data_ram[daddr]
                };
            end

            // LW : Load Word
            3'b010: begin
                drdata = {
                    data_ram[daddr+3],
                    data_ram[daddr+2],
                    data_ram[daddr+1],
                    data_ram[daddr]
                };
            end

            // LBU : Load Byte Unsigned
            3'b100: begin
                drdata = {24'b0, data_ram[daddr]};
            end

            // LHU : Load Halfword Unsigned
            3'b101: begin
                drdata = {16'b0, data_ram[daddr+1], data_ram[daddr]};
            end

            default: drdata = 32'b0;
        endcase
    end
endmodule

module data_sram #(
    parameter DEPTH = 256
) (
    input         clk,
    input         dwe,
    input  [ 2:0] itype,
    input  [31:0] daddr,
    input  [31:0] dwdata,
    output [31:0] drdata
);

    logic [7:0] data_ram[0:(DEPTH-1)];

endmodule

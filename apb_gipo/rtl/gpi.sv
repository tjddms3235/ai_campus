`timescale 1ns / 1ps

module apb_gpi (
    input  logic        PCLK,
    input  logic        PRESETn,

    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PSEL,
    input  logic        PENABLE,

    output logic [31:0] PRDATA,
    output logic        PREADY,

    input  logic [ 7:0] gpi
);

    // logic [7:0] gpi_sync;
    // logic [7:0] IDR;

    // assign PREADY = PSEL & PENABLE;

    // // 2-FF Synchronizer
    // always_ff @(posedge PCLK or negedge PRESETn) begin
    //     if (!PRESETn) begin
    //         gpi_sync <= 8'h00;
    //         IDR      <= 8'h00;
    //     end
    //     else begin
    //         gpi_sync <= gpi;
    //         IDR      <= gpi_sync;
    //     end
    // end

    // // APB Read
    // always_comb begin
    //     PRDATA = 32'b0;

    //     if (PREADY && !PWRITE) begin
    //         case (PADDR[11:0])
    //             12'h000 : PRDATA = {24'b0, IDR};
    //             default : PRDATA = 32'b0;
    //         endcase
    //     end
    // end

    logic [7:0] DDR;
    logic [7:0] IDR;
    logic [7:0] gpi_syncff0, gpi_syncff1;

    // APB response
    assign PREADY = PENABLE & PSEL;

    assign PRDATA = (PADDR[7:0] == 8'h00) ? {24'h00_0000, DDR} :
                    (PADDR[7:0] == 8'h04) ? {24'h00_0000, IDR} :
                                           32'h0000_0000;

    // GPI input control
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin
            assign gpi_syncff0[i] = (DDR[i]) ? gpi[i] : 1'b0;
        end
    endgenerate

  // 2-FF Synchronizer
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            IDR         <= 8'h00;
            gpi_syncff1 <= 8'h00;
        end
        else begin
            gpi_syncff1 <= gpi_syncff0;
            IDR         <= gpi_syncff1;
        end
    end

    // Write SL
    always_ff @(posedge PCLK) begin
        if (!PRESETn) begin
            DDR <= 8'd0;
        end else begin
            if (PREADY & PWRITE) begin
                case (PADDR[7:0])
                    8'h00: DDR <= PWDATA[7:0];
                endcase
            end
        end
    end
endmodule
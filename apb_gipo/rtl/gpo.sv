
module apb_gpo (
    input  logic        PCLK,
    input  logic        PRESETn,

    input  logic [31:0] PADDR,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PWDATA,

    output logic [31:0] PRDATA,
    output logic        PREADY,

    output logic  [ 7:0] gpo
);
  
    logic [7:0] DDR;
    logic [7:0] ODR;

    assign PREADY = PSEL & PENABLE;

    // Write SL
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            DDR <= 8'h00;
            ODR <= 8'h00;
        end
        else if (PREADY && PWRITE) begin
            case (PADDR[7:0])
                8'h00 : DDR <= PWDATA[7:0]; //offset addr : 0x00
                8'h04 : ODR <= PWDATA[7:0]; //offset addr : 0x04
            endcase
        end
    end

    // Read
    always_comb begin
        PRDATA = 32'b0;

        if (PSEL && !PWRITE) begin
            case (PADDR[11:0])
                12'h000 : PRDATA = {24'b0, DDR};
                12'h004 : PRDATA = {24'b0, ODR};
                default : PRDATA = 32'b0;
            endcase
        end
    end

    
    assign gpo[0] = DDR[0] ? ODR[0] : 1'bz;
    assign gpo[1] = DDR[1] ? ODR[1] : 1'bz;
    assign gpo[2] = DDR[2] ? ODR[2] : 1'bz;
    assign gpo[3] = DDR[3] ? ODR[3] : 1'bz;
    assign gpo[4] = DDR[4] ? ODR[4] : 1'bz;
    assign gpo[5] = DDR[5] ? ODR[5] : 1'bz;
    assign gpo[6] = DDR[6] ? ODR[6] : 1'bz;
    assign gpo[7] = DDR[7] ? ODR[7] : 1'bz;

endmodule
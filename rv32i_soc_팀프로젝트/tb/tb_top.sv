`timescale 1ns / 1ps
// ============================================================
//  tb_top : rv32i_top 통합 검증 (CPU + APB + RAM + GPIO + FND + UART)
//  - CPU 가 soc_test.S 를 실행해서 GPIO, FND, UART 를 APB 로 제어
//  - UART 는 tx 를 rx 로 되돌려 연결 (루프백)
//  - tb 는 스위치 역할 : GPIO[7:4] = 1010
// ============================================================
module tb_top;

    logic       clk, rst;
    wire  [7:0] GPIO;
    logic [3:0] fnd_com;
    logic       dp;
    logic [6:0] fnd_font;
    logic       tx, rx;
    logic [7:0] tb_en;      // 1 이면 tb 가 핀을 구동 (스위치)
    logic [7:0] tb_in;      // 스위치 값
    int err = 0;

    logic [7:0] GPO;
    logic [7:0] GPI = 8'h00;      // SW0~7 (이 테스트에서는 안 씀)
    rv32i_top dut (.*);

    // UART 루프백 : 보낸 글자를 그대로 받음
    assign rx = tx;

    // 스위치 : tb_en = 1 인 핀만 tb 가 구동, 나머지는 Z
    assign GPIO[0] = tb_en[0] ? tb_in[0] : 1'bz;
    assign GPIO[1] = tb_en[1] ? tb_in[1] : 1'bz;
    assign GPIO[2] = tb_en[2] ? tb_in[2] : 1'bz;
    assign GPIO[3] = tb_en[3] ? tb_in[3] : 1'bz;
    assign GPIO[4] = tb_en[4] ? tb_in[4] : 1'bz;
    assign GPIO[5] = tb_en[5] ? tb_in[5] : 1'bz;
    assign GPIO[6] = tb_en[6] ? tb_in[6] : 1'bz;
    assign GPIO[7] = tb_en[7] ? tb_in[7] : 1'bz;

    always #5 clk = ~clk;

    // APB 전송 로그
    always @(posedge clk) begin
        if (dut.PENABLE && dut.READY && !(dut.PADDR == 32'h2000_4000 && !dut.PWRITE))   // STS 폴링 로그는 생략
            $display("[%6t] APB %s addr=%h %s=%h   GPIO=%b", $time,
                     dut.PWRITE ? "WRITE" : "READ ", dut.PADDR,
                     dut.PWRITE ? "wdata" : "rdata",
                     dut.PWRITE ? dut.PWDATA : dut.rdata, GPIO);
    end

    // 결과 비교 : 다르면 err 증가
    task check(input string name, input [31:0] act, input [31:0] exp_val);
        if (act === exp_val) $display("  PASS %-14s = %h", name, act);
        else begin
            $display("  FAIL %-14s = %h (expected %h)", name, act, exp_val);
            err++;
        end
    endtask

    initial begin
`ifdef VCS
        $fsdbDumpfile("top.fsdb");
        $fsdbDumpvars(0, tb_top, "+all");
`elsif __ICARUS__
        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);
`endif
        // 초기화 + 스위치 설정
        clk   = 0;
        rst   = 1;              // 버튼 누른 상태 = 리셋
        tb_en = 8'hF0;          // 위 4핀 = 스위치
        tb_in = 8'hA0;          // 스위치 = 1010
        repeat (3) @(posedge clk);
        rst   = 0;

        // 프로그램 끝 : jal x0, 0 을 DECODE 하면 종료
        fork
            wait (dut.instr == 32'h0000_006f &&
                  dut.U_RV32I_CPU.U_RC32I_CONTROL_UNIT.c_state == 3'd1);
            begin
                repeat (400000) @(posedge clk);   // UART 1글자 = 약 104,000 클럭
                $display("TIMEOUT");
                $finish;
            end
        join_any
        repeat (5) @(posedge clk);

        $display("\n==== rv32i_top check ====");
        check("s1 GPIO IDR", dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[9],  32'h0000_00A0);
        check("s2 GPIO DDR", dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[18], 32'h0000_000F);
        check("s3 GPIO ODR", dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[19], 32'h0000_0005);
        check("LED GPIO[3:0]", {28'd0, GPIO[3:0]}, 32'h0000_000A);
        check("s4 FND ODR0", dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[20], 32'h3132_3334);
        check("s5 FND DDR",  dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[21], 32'h0000_0000);
        check("s6 UART RXD", dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[22], 32'h0000_004B);
        check("s7 UART STS", dut.U_RV32I_CPU.U_RV32I_DATAPATH.U_REG_FILE.register_file[23], 32'h0000_0005);

        if (err == 0) $display("\n*** rv32i_top ALL PASS ***\n");
        else          $display("\n*** FAIL count = %0d ***\n", err);
        $finish;
    end

endmodule

`timescale 1ns / 1ps



module tb_uart_fifo_ascii;
    
    parameter TB_TICK_COUNT = 4;
    localparam BIT_TIME = 10 * TB_TICK_COUNT * 16;

    reg clk, rst, rx;
    wire tx;
    reg result_done, result_valid;
    reg [1:0] result_type;
    reg [39:0] result_data;
    wire uart_R, uart_L, uart_U, uart_D;
    wire stopwatch, watch, sr04_start, dht11_start;
    wire sender_ready, sender_busy;

    
    reg [7:0] commands [0:12];
    reg [7:0] command;
    integer n, b;

    
    reg [7:0] tx_byte;
    integer tx_bit;

    reg [255:0] uart_tx_result;
    reg uart_new_line;

    UART_FIFO_ASCII dut (
        .clk(clk), .rst(rst), .rx(rx), .tx(tx),
        .uart_R(uart_R), .uart_L(uart_L),
        .uart_U(uart_U), .uart_D(uart_D),
        .stopwatch(stopwatch), .watch(watch),
        .sr04_start(sr04_start), .dht11_start(dht11_start),
        .result_done(result_done), .result_valid(result_valid),
        .result_type(result_type), .result_data(result_data),
        .sender_ready(sender_ready), .sender_busy(sender_busy)
    );

    defparam dut.U_UART_FIFO_LOOPBACK.U_BAUD_TICK_GEN.F_COUNT = TB_TICK_COUNT;

    // 100 MHz 클록: 주기 10 ns
    always #5 clk = ~clk;

    initial begin
        wait (rst == 0);
        forever begin
            @(negedge tx);
            #(BIT_TIME / 2);
            for (tx_bit = 0; tx_bit < 8; tx_bit = tx_bit + 1) begin
                #(BIT_TIME);
                tx_byte[tx_bit] = tx;
            end
            #(BIT_TIME); 
            $write("%c", tx_byte);

            if (tx_byte == 8'h0A) begin
                uart_new_line = 1;
            end else if (tx_byte != 8'h0D) begin
                if (uart_new_line)
                    uart_tx_result = {248'd0, tx_byte};
                else
                    uart_tx_result = {uart_tx_result[247:0], tx_byte};
                uart_new_line = 0;
            end
        end
    end

    initial begin
        clk = 0;
        rst = 1;
        rx = 1;
        result_done = 0;
        result_valid = 0;
        result_type = 0;
        result_data = 0;
        tx_byte = 0;
        uart_tx_result = 0;
        uart_new_line = 1;
        command = 0;

        commands[0] = "0";
        commands[1] = "1";
        commands[2] = "2";
        commands[3] = "3";
        commands[4] = "r";
        commands[5] = "R";
        commands[6] = "c";
        commands[7] = "C";
        commands[8] = "u";
        commands[9] = "U";
        commands[10] = "l";
        commands[11] = "L";
        commands[12] = "?";

        #30;
        rst = 0;
        #20;
        

        $display("TEST 1: UART commands 0 1 2 3 r R c C u U l L ?");
        
        for (n = 0; n < 13; n = n + 1) begin
            command = commands[n];
            rx = 0; 
            #(BIT_TIME);
            for (b = 0; b < 8; b = b + 1) begin
                rx = command[b]; 
                #(BIT_TIME);
            end
            rx = 1; 
            #(BIT_TIME);
            #30;
        end

        $display("TEST 2: WATCH, expected 12:00:00:00");
        #30;
        result_type = 2'b01;
        result_valid = 1;
        result_data = {16'd0, 5'd12, 6'd0, 6'd0, 7'd0};
        #10; result_done = 1;
        #10; result_done = 0;
        #30;

        #(BIT_TIME * 200);

        $display("TEST 3: STOPWATCH, expected 01:23:45:67");
        #30;
        result_type = 2'b00;
        result_valid = 1;
        result_data = {16'd0, 5'd1, 6'd23, 6'd45, 7'd67};
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 200);

        $display("TEST 4: SR04, expected 0123cm");
        #30;
        result_type = 2'b10;
        result_valid = 1;
        result_data = 40'd123;
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 150);

        $display("TEST 5: DHT11, expected H=055.30%% T=024.70C");
        #30;
        result_type = 2'b11;
        result_valid = 1;
        // 습도 정수/소수, 온도 정수/소수, 체크섬
        result_data = {8'd55, 8'd3, 8'd24, 8'd7, 8'd89};
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 300);

        $display("TEST 6: invalid SR04 and DHT11, expected xxxx twice");
        #30;
        result_type = 2'b10;
        result_valid = 0;
        result_data = 40'd123;
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 120);

        #30;
        result_type = 2'b11;
        result_valid = 0;
        result_data = 40'd0;
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 120);

        $display("TEST 7: request during busy, expected only 12:00:00:00");
        #30;
        result_type = 2'b01;
        result_valid = 1;
        result_data = {16'd0, 5'd12, 6'd0, 6'd0, 7'd0};
        #10; result_done = 1;
        #10; result_done = 0;
        #30;

        result_type = 2'b10;
        result_data = 40'd456;
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 300);

        $display("TEST 8: wait ready, expected 00:00:00:00 then 9999cm");
        wait (sender_ready == 1);
        #30;
        result_type = 2'b00;
        result_valid = 1;
        result_data = {16'd0, 5'd0, 6'd0, 6'd0, 7'd0};
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        wait (sender_ready == 1);
    
        @(negedge clk);
        #30;
        result_type = 2'b10;
        result_data = 40'd9999;
        #10; result_done = 1;
        #10; result_done = 0;
        #30;
        #(BIT_TIME * 350);

        $display("TEST 9: back-to-back UART 222, observe sr04_start pulses");
        command = "2";
  
        for (n = 0; n < 3; n = n + 1) begin
            rx = 0;
            #(BIT_TIME);
            for (b = 0; b < 8; b = b + 1) begin
                rx = command[b];
                #(BIT_TIME);
            end
            rx = 1;
            #(BIT_TIME);
        end
        #30;
        #(BIT_TIME * 20);

        $display("TEST 10: hold done high, expected 0000cm twice");
        #30;
        result_type = 2'b10;
        result_valid = 1;
        result_data = 40'd0;
        #10; result_done = 1;
        #30;
        wait (sender_ready == 1);
  
        @(posedge clk);
        #1;
        @(negedge clk);
        result_done = 0;
        #(BIT_TIME * 300);

        $display("SIMULATION FINISHED - compare UART text and waveforms");
        $finish;
    end

    initial begin
        #(BIT_TIME * 20000);
        $display("TIMEOUT: simulation did not finish");
        $finish;
    end
endmodule

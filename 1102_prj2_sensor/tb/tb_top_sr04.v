
`timescale 1ns / 1ps

module tb_top_sr04;

    reg clk, rst, btnR, echo;
    wire trig;
    wire [23:0] sr04_data;
    wire sr04_valid;
    wire [3:0] fnd_com;
    wire [7:0] fnd_font;

    integer pass_count, fail_count;
    integer i;
    reg [3:0] digit;
    reg [3:0] expected_digit;
    reg [3:0] seen_digits;
    reg fnd_error;

    integer valid_count;
    integer timeout_valid_count;

    time trig_start_time;
    time trig_width;

    top_sr04 dut (
        .clk(clk),
        .rst(rst),
        .btnR(btnR),
        .echo(echo),
        .trig(trig),
        .sr04_data(sr04_data),
        .sr04_valid(sr04_valid),
        .fnd_com(fnd_com),
        .fnd_font(fnd_font)
    );

    // 100MHz Clock
    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (rst)
        valid_count <= 0;
        else if (sr04_valid)
            valid_count <= valid_count + 1;
    end

    task check;
        input condition;
        input [255:0] test_name;
        begin
            if (condition) begin
                pass_count = pass_count + 1;
                $display("[PASS] %0s", test_name);
            end
            else begin
                fail_count = fail_count + 1;
                $display("[FAIL] %0s", test_name);
            end
        end
    endtask

    // FND Pattern Decoder
    function [3:0] decode_fnd;
        input [7:0] font;
        begin
            case (font)
                8'hC0: decode_fnd = 0;
                8'hF9: decode_fnd = 1;
                8'hA4: decode_fnd = 2;
                8'hB0: decode_fnd = 3;
                8'h99: decode_fnd = 4;
                8'h92: decode_fnd = 5;
                8'h82: decode_fnd = 6;
                8'hF8: decode_fnd = 7;
                8'h80: decode_fnd = 8;
                8'h90: decode_fnd = 9;
                default: decode_fnd = 15;
            endcase
        end
    endfunction

    // FND Display Verification
    task check_fnd;
        input [15:0] expected_distance;
        integer j;
        begin
            seen_digits = 4'b0000;
            fnd_error = 0;

            for (j = 0; j < 200000; j = j + 1) begin
                @(negedge clk);
                digit = decode_fnd(fnd_font);

                case (fnd_com)
                    4'b1110: begin
                        expected_digit =
                            expected_distance % 10;
                        seen_digits[0] = 1;
                    end
                    4'b1101: begin
                        expected_digit =
                            (expected_distance / 10) % 10;
                        seen_digits[1] = 1;
                    end
                    4'b1011: begin
                        expected_digit =
                            (expected_distance / 100) % 10;
                        seen_digits[2] = 1;
                    end
                    4'b0111: begin
                        expected_digit =
                            (expected_distance / 1000) % 10;
                        seen_digits[3] = 1;
                    end
                    default: begin
                        expected_digit = 15;
                        fnd_error = 1;
                    end
                endcase

                if (digit !== expected_digit)
                    fnd_error = 1;
            end

            check((seen_digits == 4'b1111) &&
                  !fnd_error, "FND Display");
        end
    endtask

    // Sensor Measurement
    task measure_distance;
        input integer echo_us;
        input [15:0] expected_distance;
        integer previous_valid_count;

        begin
            previous_valid_count = valid_count;

            @(negedge clk);
            btnR = 1;

            @(posedge trig);
            trig_start_time = $time;

            @(negedge clk);
            btnR = 0;

            @(negedge trig);
            trig_width = $time - trig_start_time;

            check(trig_width == 11000,
                  "TRIG Width 11us");

            #2000;

            echo = 1;
            #(echo_us * 1000);
            echo = 0;

            @(posedge sr04_valid);

            check(sr04_valid == 1'b1, "SR04 Valid Asserted");

            @(negedge clk);
            check(sr04_valid == 1'b1, "SR04 Valid Pulse High");

            @(negedge clk);
            check (sr04_valid == 1'b0, "SR04 Valid Pulse LOW");


            check(sr04_data == expected_distance,
                  "24-bit Distance Data");
            
            check(valid_count == previous_valid_count + 1, "SR04 Valid Count");

            check_fnd(expected_distance);

            // STOP state completion
            #12000000;
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        btnR = 0;
        echo = 0;

        pass_count = 0;
        fail_count = 0;
        
        timeout_valid_count = 0;

        #100;
        rst = 0;

        // TC01 Reset
        #100;
        check(sr04_data == 0, "Reset");

        // TC02 10cm
        measure_distance(600, 10);

        // TC03 20cm
        measure_distance(1200, 20);

        // TC04 Timeout
        timeout_valid_count = valid_count;

        @(negedge clk);
        btnR = 1;

        @(posedge trig);

        @(negedge clk);
        btnR = 0;

        @(negedge trig);        

        #32000000;

        check(sr04_data == 20,
              "Timeout Distance Hold");

        check(valid_count == timeout_valid_count, "Timeout No Valid Pulse");

        check(sr04_valid == 1'b0, "Timeout Valid Low");

        $display("==========================");
        $display("Total PASS = %0d", pass_count);
        $display("Total FAIL = %0d", fail_count);
        $display("==========================");

        $finish;
    end

endmodule


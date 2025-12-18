`timescale 1ns/1ps

module GRAND_pipelined_multi_tb;

    reg clk, rst;
    reg [6:0] c_hat;
    wire [6:0] decoded_word;
    wire [3:0] decoded_msg;
    wire done;
    wire [15:0] total_cycles;

    // Instantiate DUT
    GRAND_pipelined uut (
        .clk(clk),
        .rst(rst),
        .c_hat(c_hat),
        .decoded_word(decoded_word),
        .decoded_msg(decoded_msg),
        .done(done),
        .total_cycles(total_cycles)
    );

    // Clock
    always #5 clk = ~clk;

    // Encode using generator matrix
    function [6:0] encode;
        input [3:0] msg;
        reg [6:0] codeword;
        begin
            codeword[6] = msg[3] ^ msg[2] ^ msg[0];
            codeword[5] = msg[2] ^ msg[1];
            codeword[4] = msg[1] ^ msg[0];
            codeword[3] = msg[3];
            codeword[2] = msg[2];
            codeword[1] = msg[1];
            codeword[0] = msg[0];
            encode = codeword;
        end
    endfunction

    integer i;
    reg [3:0] msg_array[0:9];
    reg [6:0] encoded_array[0:9];
    reg [6:0] noisy_array[0:9];
    integer total_cycles_all;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, GRAND_pipelined_multi_tb);

        clk = 0;
        rst = 1;
        c_hat = 7'b0;
        total_cycles_all = 0;

        // Generate 10 random 4-bit messages
        for (i = 0; i < 10; i = i + 1) begin
            msg_array[i] = $urandom_range(0, 15);
            encoded_array[i] = encode(msg_array[i]);

            // Corrupt one random bit
            noisy_array[i] = encoded_array[i] ^ (7'b1 << $urandom_range(0,6));
        end

        #20 rst = 0;

        for (i = 0; i < 10; i = i + 1) begin
            $display("\n=== Test %0d ===", i);
            $display("Original msg         : %b", msg_array[i]);
            $display("Encoded codeword     : %b", encoded_array[i]);
            $display("Noisy c_hat input    : %b", noisy_array[i]);

            c_hat = noisy_array[i];

            wait(done == 1);

            $display("Decoded codeword     : %b", decoded_word);
            $display("Recovered message     : %b", decoded_msg);
            $display("Cycles for this word : %d", total_cycles);
            if (decoded_msg == msg_array[i])
                $display("Correctly decoded.");
            else
                $display("Incorrect decoding.");

            total_cycles_all = total_cycles_all + total_cycles;

            // Reset module for next input
            rst = 1; #10;
            rst = 0;
        end

        $display("\n===== SUMMARY =====");
        $display("Total cycles for 10 words: %d", total_cycles_all);
        $display("Average cycles per word : %f", total_cycles_all / 10.0);

        $finish;
    end

endmodule

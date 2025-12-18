`timescale 1ns/1ps

module GRAND_pipelined_tb;

    reg clk;
    reg rst;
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

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Encoder: Hamming(7,4)
    function [6:0] encode;
        input [3:0] msg;
        reg p1, p2, p3;
        begin
            encode[4] = msg[0];
            encode[2] = msg[1];
            encode[1] = msg[2];
            encode[0] = msg[3];

            p1 = encode[4] ^ encode[2] ^ encode[0];
            p2 = encode[4] ^ encode[1] ^ encode[0];
            p3 = encode[2] ^ encode[1] ^ encode[0];

            encode[6] = p1;
            encode[5] = p2;
            encode[3] = p3;
        end
    endfunction

    // Test message
    reg [3:0] msg;
    reg [6:0] codeword;
    reg [6:0] noisy_codeword;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, GRAND_pipelined_tb);

        $display("===== PIPELINED GRAND SINGLE MESSAGE TEST =====");

        // Step 1: Choose test message
        msg = 4'b1101;
        codeword = encode(msg);
        $display("Original 4-bit message     : %b", msg);
        $display("Encoded 7-bit codeword     : %b", codeword);

        // Step 2: Corrupt one bit
        noisy_codeword = codeword ^ 7'b0001000;  // flip bit 3
        $display("Noisy c_hat (input)        : %b", noisy_codeword);

        // Step 3: Apply reset
        rst = 1;
        c_hat = 7'b0000000;
        #20;

        // Step 4: Deassert reset and load c_hat
        rst = 0;
        c_hat = noisy_codeword;

        // Step 5: Wait for GRAND to finish
        wait(done == 1);

        $display("\n===== DECODING RESULT =====");
        $display("Decoded 7-bit codeword     : %b", decoded_word);
        $display("Recovered 4-bit message    : %b", decoded_msg);
        $display("Total cycles taken         : %d", total_cycles);

        #20;
        $finish;
    end

endmodule

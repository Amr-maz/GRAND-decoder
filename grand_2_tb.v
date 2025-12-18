`timescale 1ns/1ps

module GRAND_basic_tb;

    reg clk;
    reg rst;
    reg [6:0] c_hat;
    wire [6:0] decoded_word;
    wire done;
    wire [15:0] total_cycles;

    reg [3:0] msg;
    reg [6:0] original_codeword;
    reg [6:0] noisy_codeword;

    // Instantiate DUT
    GRAND_basic uut (
        .clk(clk),
        .rst(rst),
        .c_hat(c_hat),
        .decoded_word(decoded_word),
        .done(done),
        .total_cycles(total_cycles)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Helper function: Generator Matrix G encoding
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

    // Test sequence
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, GRAND_basic_tb);

        $monitor("%0t | c_hat = %b | decoded_word = %b | done = %b | total_cycles = %d",
                  $time, c_hat, decoded_word, done, total_cycles);

        // Choose message
        msg = 4'b1101;
        original_codeword = encode(msg);
        $display("Original Codeword (from msg 1101): %b", original_codeword);

        // Inject 1-bit noise
        noisy_codeword = original_codeword ^ 7'b0001000;
        $display("Noisy Codeword (after error): %b", noisy_codeword);

        // Apply reset
        rst = 1;
        c_hat = 0;
        #20;

        // Start decoding
        rst = 0;
        c_hat = noisy_codeword;

        // Wait until done
        wait(done == 1);

        $display("Final Decoded Word: %b", decoded_word);
        $display("Total cycles taken: %d", total_cycles);

        #20;
        $finish;
    end

endmodule

`timescale 1ns/1ps

module GRAND_basic_tb;

    reg clk;
    reg rst;
    reg [6:0] c_hat;
    wire [6:0] decoded_word;
    wire [3:0] decoded_msg;
    wire done;
    wire [15:0] total_cycles;

    // Internal debug wires
    wire [6:0] w_current_internal;
    wire [6:0] candidate_internal;
    wire       is_valid_internal;

    assign w_current_internal = uut.w_current;
    assign candidate_internal = uut.candidate;
    assign is_valid_internal  = uut.is_valid;

    // Instantiate DUT
    GRAND_basic uut (
        .clk(clk),
        .rst(rst),
        .c_hat(c_hat),
        .decoded_word(decoded_word),
        .decoded_msg(decoded_msg),
        .done(done),
        .total_cycles(total_cycles)
    );

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Hamming(7,4) encoder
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

    // Variables for performance
    integer i;
    integer NUM_TESTS = 10;
    reg [3:0] msg;
    reg [6:0] codeword, noisy_codeword;
    integer total_all_cycles = 0;
    integer max_cycles = 0;
    integer correct_count = 0;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, GRAND_basic_tb);

        $display("===== GRAND BASIC BENCHMARK =====\n");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin
            // Random 4-bit message
            msg = $random % 16;
            codeword = encode(msg);

            // Inject 1-bit error at random position
            noisy_codeword = codeword ^ (7'b1 << ($random % 7));

            // Reset and apply c_hat
            rst = 1;
            c_hat = 0;
            #20;
            rst = 0;
            c_hat = noisy_codeword;

            // Wait for decoding
            wait(done);

            // Show debug info
            $display("--- Trial %0d ---", i+1);
            $display("Original 4-bit message : %b", msg);
            $display("Encoded 7-bit codeword : %b", codeword);
            $display("Noisy c_hat (received) : %b", noisy_codeword);
            $display("Decoded codeword       : %b", decoded_word);
            $display("Decoded 4-bit message  : %b", decoded_msg);
            $display("Cycles taken           : %0d", total_cycles);
            $display("");

            // Performance tracking
            total_all_cycles = total_all_cycles + total_cycles;
            if (total_cycles > max_cycles)
                max_cycles = total_cycles;
            if (decoded_msg == msg)
                correct_count = correct_count + 1;

            #20;
        end

        // Summary
        $display("===== GRAND BASIC PERFORMANCE =====");
        $display("Tests run               : %0d", NUM_TESTS);
        $display("Correct decodings       : %0d", correct_count);
        $display("Success rate            : %0.1f%%", 100.0 * correct_count / NUM_TESTS);
        $display("Average cycles/decoding : %0.2f", total_all_cycles * 1.0 / NUM_TESTS);
        $display("Max decoding latency    : %0d cycles", max_cycles);
        $display("====================================");

        #20;
        $finish;
    end

endmodule

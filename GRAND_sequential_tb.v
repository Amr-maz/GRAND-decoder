//iter 2 we modified the G matrix to match the H in cmc
`timescale 1ns/1ps

module GRAND_basic_tb;

    reg clk;
    reg rst;
    reg [6:0] c_hat;
    wire [6:0] decoded_word;
    wire [3:0] decoded_msg;
    wire done;
    wire [15:0] total_cycles;

    reg [3:0] msg;
    reg [6:0] original_codeword;
    reg [6:0] noisy_codeword;

    // Wires for internal debug
    wire [6:0] w_current_internal;
    wire [6:0] candidate_internal;
    wire       is_valid_internal;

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

    // Internal signal access
    assign w_current_internal = uut.w_current;
    assign candidate_internal = uut.candidate;
    assign is_valid_internal  = uut.is_valid;

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Encoder: (7,4) Hamming
    function [6:0] encode;
        input [3:0] msg;
        reg p1, p2, p3;
        begin
            encode[4] = msg[0]; // d0
            encode[2] = msg[1]; // d1
            encode[1] = msg[2]; // d2
            encode[0] = msg[3]; // d3

            p1 = encode[4] ^ encode[2] ^ encode[0];
            p2 = encode[4] ^ encode[1] ^ encode[0];
            p3 = encode[2] ^ encode[1] ^ encode[0];

            encode[6] = p1;
            encode[5] = p2;
            encode[3] = p3;
        end
    endfunction

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, GRAND_basic_tb);

        $display("==== GRAND_basic Simulation ====");

        // Setup: Message & Codeword
        msg = 4'b1101;
        original_codeword = encode(msg);
        $display("Original 4-bit message      : %b", msg);
        $display("Encoded 7-bit codeword      : %b", original_codeword);

        // Inject noise (flip one bit)
        noisy_codeword = original_codeword ^ 7'b0001000;
        $display("Noisy codeword (after error): %b", noisy_codeword);

        // Reset
        rst = 1;
        c_hat = 0;
        #20;

        // Deassert reset and start
        rst = 0;
        c_hat = noisy_codeword;

        $display("\n--- Decoding Trace ---");
        $display("Cycle\tw_current\tcandidate\tvalid?");

        // Monitor loop: prints each step until done
        fork
            begin
                while (!done) begin
                    @(posedge clk);
                    $display("%0d\t%b\t%b\t%b",
                        total_cycles, w_current_internal, candidate_internal, is_valid_internal);
                end
            end

            begin
                wait(done);
                @(posedge clk); // one extra cycle for signal propagation
                $display("\n--- Decoding Result ---");
                $display("Recovered 7-bit codeword    : %b", decoded_word);
                $display("Recovered 4-bit message     : %b", decoded_msg);
                $display("Total cycles taken          : %d", total_cycles);
                #20;
                $finish;
            end
        join
    end

endmodule

// in this iteration we added the "track the closest valid word mechanism"

module GRAND_basic (
    input  wire clk,
    input  wire rst,
    input  wire [6:0] c_hat,
    output reg  [6:0] decoded_word,
    output reg        done,
    output reg [15:0] total_cycles
);

    // Internal signals
    reg [6:0] w_current;
    wire [6:0] w_next;
    wire [6:0] candidate;
    wire       is_valid;

    reg [7:0] guess_counter;
    parameter B = 20;

    // Best match tracking
    reg [6:0] best_candidate;
    reg [2:0] best_distance;
    reg       best_valid;

    // Module instances
    NEP nep_inst (
        .w_in(w_current),
        .w_out(w_next)
    );

    XOR_2W xor_inst (
        .c_hat(c_hat),
        .w(w_current),
        .candidate(candidate)
    );

    CMC cmc_inst (
        .candidate(candidate),
        .is_valid(is_valid)
    );

    // Hamming distance function
    function [2:0] hamming_distance;
        input [6:0] a, b;
        integer i;
        begin
            hamming_distance = 0;
            for (i = 0; i < 7; i = i + 1)
                hamming_distance = hamming_distance + (a[i] ^ b[i]);
        end
    endfunction

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            w_current     <= 7'b0000000;
            guess_counter <= 0;
            decoded_word  <= 7'b0000000;
            done          <= 0;
            total_cycles  <= 0;
            best_candidate <= 0;
            best_distance  <= 7;
            best_valid     <= 0;
        end else if (!done) begin
            total_cycles <= total_cycles + 1;

            $display("Cycle %0d: w_current = %b, candidate = %b, is_valid = %b",
                      total_cycles, w_current, candidate, is_valid);

            if (is_valid) begin
                if (!best_valid || (hamming_distance(candidate, c_hat) < best_distance)) begin
                    best_candidate <= candidate;
                    best_distance  <= hamming_distance(candidate, c_hat);
                    best_valid     <= 1;
                end
            end

            if (guess_counter == B) begin
                decoded_word <= best_candidate;
                done <= 1;
                $display("Decoding complete! Final chosen candidate = %b (distance = %0d)", best_candidate, best_distance);
            end else begin
                w_current <= w_next;
                guess_counter <= guess_counter + 1;
            end
        end
    end

endmodule

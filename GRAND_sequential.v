//iter 2 : the G  and H matrices were inconsistent and not working so we made new ones with correct column order
module GRAND_basic (
    input  wire clk,
    input  wire rst,
    input  wire [6:0] c_hat,
    output reg  [6:0] decoded_word,
    output reg  [3:0] decoded_msg,
    output reg        done,
    output reg [15:0] total_cycles
);
    reg [6:0] w_current;
    wire [6:0] w_next;
    wire [6:0] candidate;
    wire       is_valid;

    reg [7:0] guess_counter;
    parameter B = 20;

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

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            w_current     <= 7'b0000000;
            guess_counter <= 0;
            decoded_word  <= 7'b0000000;
            decoded_msg   <= 4'b0000;
            done          <= 0;
            total_cycles  <= 0;
        end else if (!done) begin
            total_cycles <= total_cycles + 1;

            if (is_valid || guess_counter == B) begin
                decoded_word <= candidate;

                // Decode message from candidate using standard bit positions
                decoded_msg[3] <= candidate[0]; // d3
                decoded_msg[2] <= candidate[1]; // d2
                decoded_msg[1] <= candidate[2]; // d1
                decoded_msg[0] <= candidate[4]; // d0

                done <= 1;
            end else begin
                w_current <= w_next;
                guess_counter <= guess_counter + 1;
            end
        end
    end
endmodule

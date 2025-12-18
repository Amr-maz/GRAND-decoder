module GRAND_pipelined (
    input  wire        clk,
    input  wire        rst,
    input  wire [6:0]  c_hat,
    output reg  [6:0]  decoded_word,
    output reg  [3:0]  decoded_msg,
    output reg         done,
    output reg  [15:0] total_cycles
);

    parameter B = 20;

    reg [6:0] w_current;
    reg [6:0] w_s1, w_s2;
    reg [6:0] candidate_s3, candidate_s4;
    reg       is_valid_s4;

    reg [7:0] guess_counter;

    // Pipeline valid flags
    reg valid_s1, valid_s2, valid_s3, valid_s4, valid_s5;

    // Module wires
    wire [6:0] w_next;
    wire [6:0] candidate;
    wire       is_valid;

    // Modules
    NEP nep_inst (
        .w_in(w_current),
        .w_out(w_next)
    );

    XOR_2W xor_inst (
        .c_hat(c_hat),
        .w(w_s2),
        .candidate(candidate)
    );

    CMC cmc_inst (
        .candidate(candidate),
        .is_valid(is_valid)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Initialize guess to 0 explicitly
            w_current       <= 7'b0000000;
            w_s1            <= 7'b0000000;
            w_s2            <= 7'b0000000;
            candidate_s3    <= 7'b0000000;
            candidate_s4    <= 7'b0000000;
            decoded_word    <= 7'b0000000;
            decoded_msg     <= 4'b0000;
            is_valid_s4     <= 0;
            guess_counter   <= 0;
            total_cycles    <= 0;
            done            <= 0;

            valid_s1 <= 0;
            valid_s2 <= 0;
            valid_s3 <= 0;
            valid_s4 <= 0;
            valid_s5 <= 0;
        end
        else if (!done) begin
            total_cycles <= total_cycles + 1;

            // Pipeline shifts
            w_s1         <= w_current;
            w_s2         <= w_s1;
            candidate_s3 <= candidate;
            candidate_s4 <= candidate_s3;
            is_valid_s4  <= is_valid;

            // Shift valid flags
            valid_s1 <= 1;
            valid_s2 <= valid_s1;
            valid_s3 <= valid_s2;
            valid_s4 <= valid_s3;
            valid_s5 <= valid_s4;

            // Accept result only if pipeline is ready and match found
            if (valid_s4 && valid_s5 && (is_valid || guess_counter >= B)) begin
                decoded_word <= candidate_s4;
                decoded_msg[3] <= candidate_s4[0];
                decoded_msg[2] <= candidate_s4[1];
                decoded_msg[1] <= candidate_s4[2];
                decoded_msg[0] <= candidate_s4[4];
                done <= 1;
            end

            // Next noise guess
            w_current <= w_next;
            guess_counter <= guess_counter + 1;
        end
    end

endmodule

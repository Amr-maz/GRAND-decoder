module NEP (
    input  wire [6:0] w_in,
    output reg  [6:0] w_out
);

    // Hamming weight function
    function [2:0] hamming_weight;
        input [6:0] x;
        integer i;
        begin
            hamming_weight = 0;
            for (i = 0; i < 7; i = i + 1)
                hamming_weight = hamming_weight + x[i];
        end
    endfunction

    always @(*) begin
        integer i, j;
        reg [2:0] weight, next_weight;
        reg found;

        weight = hamming_weight(w_in);
        found = 0;
        w_out = 7'b0000000;

        // 1. Search LOWER values with same Hamming weight (reverse lex)
        for (i = w_in - 1; i >= 0 && !found; i = i - 1) begin
            if (hamming_weight(i[6:0]) == weight) begin
                w_out = i[6:0];
                found = 1;
            end
        end

        // 2. If none found, go to next higher weight and highest lex values
        if (!found) begin
            for (next_weight = weight + 1; next_weight <= 7 && !found; next_weight = next_weight + 1) begin
                for (j = 127; j >= 0 && !found; j = j - 1) begin
                    if (hamming_weight(j[6:0]) == next_weight) begin
                        w_out = j[6:0];
                        found = 1;
                    end
                end
            end
        end

        // 3. If none found (end of space), wrap around to all 0s
        if (!found)
            w_out = 7'b0000000;
    end

endmodule

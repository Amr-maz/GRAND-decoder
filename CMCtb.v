`timescale 1ns / 1ps

module CMC_tb;

    reg [6:0] candidate;
    wire is_valid;

    // Instantiate the CMC module
    CMC uut (
        .candidate(candidate),
        .is_valid(is_valid)
    );

    initial begin
        $dumpfile("dump.vcd"); // For waveform viewing
        $dumpvars(0, CMC_tb);

        // Display header
        $display("Time\tCandidate\tis_valid");

        // Test case 1: Valid codeword
        //  Example valid Hamming (7,4) codeword:  0000000
        //  (this is a trivial codeword that passes parity-checks)
        #10 candidate = 7'b0000000;  // VALID
        $monitor("%0t\t%b\t%b", $time, candidate, is_valid);

        // Wait a little, then switch
        #20 candidate = 7'b1010101;  // INVALID
        // (Picked randomly, will usually fail parity check)

        #20 $finish;
    end

endmodule

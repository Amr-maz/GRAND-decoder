`timescale 1ns / 1ps

module NEP_tb;

    // Inputs
    reg [6:0] w_in;  // 7 bits now

    // Output
    wire [6:0] w_out;  // 7 bits now

    // Instantiate the NEP module
    NEP uut (
        .w_in(w_in),
        .w_out(w_out)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, NEP_tb);

        // Monitor values
        $display("Time\tw_in\t\tw_out");
        $monitor("%0t\t%b\t%b", $time, w_in, w_out);

        // Initialize input to 0001000 (7 bits, MSB first)
        w_in = 7'b0010000; // This is "bit 5 set" in 7-bit number

        // Wait to observe output
        #10;

        // Simulate multiple guesses
        w_in = w_out; #10;
        w_in = w_out; #10;
        w_in = w_out; #10;

        $finish;
    end

endmodule

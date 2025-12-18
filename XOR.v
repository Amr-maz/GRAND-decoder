module XOR_2W (
    input  wire [6:0] c_hat,
    input  wire [6:0] w,
    output wire [6:0] candidate
);

    assign candidate = c_hat ^ w;

endmodule

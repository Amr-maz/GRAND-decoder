module CMC (
    input  wire [6:0] candidate,
    output reg        is_valid
);
    reg [6:0] H [2:0];
    reg [2:0] syndrome;
    integer i;

    initial begin
        H[0] = 7'b1110000;
        H[1] = 7'b1001100;
        H[2] = 7'b0101010;
    end

    always @(*) begin
        for (i = 0; i < 3; i = i + 1)
            syndrome[i] = ^(candidate & H[i]);
        is_valid = (syndrome == 3'b000);
    end
endmodule

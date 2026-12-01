module switch_sync (
    input logic [15:0] switch,
    input logic clk, rst,
    output logic [3:0] swout, 
    output logic swvalid
);

logic [15:0] s1, s2, s3, fall;

assign swout[0] = fall[1] | fall[3] | fall[5] | fall[7] | fall[9] | fall[11] | fall[13] | fall[15];
assign swout[1] = fall[2] | fall[3] | fall[6] | fall[7] | fall[10] | fall[11] | fall[14] | fall[15];
assign swout[2] = fall[4] | fall[5] | fall[6] | fall[7] | fall[12] | fall[13] | fall[14] | fall[15];
assign swout[3] = fall[8] | fall[9] | fall[10] | fall[11] | fall[12] | fall[13] | fall[14] | fall[15];

always_ff @ (posedge clk or posedge rst) begin
    if(rst) begin
        s1 <= 0;
        s2 <= 0;
        s3 <= 0;
    end
    else begin
        s1 <= switch;
        s2 <= s1;
        s3 <= s2;
    end
end

assign fall = s3 & ~s2;
assign swvalid = (fall != 0) && ((fall & (fall - 1)) == 0);

endmodule
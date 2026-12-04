module compare(
    input logic [3:0] swout, rd1,
    input logic swvalid,
    output logic correct, incorrect
);

always_comb begin
    if(swvalid) begin
        if(swout == rd1) begin
            correct = 1'b1;
            incorrect = 1'b0;
        end
        else begin
            incorrect = 1'b1;
            correct = 1'b0;
        end
    end
    else begin
        correct = 1'b0;
        incorrect = 1'b0;
    end
end

endmodule
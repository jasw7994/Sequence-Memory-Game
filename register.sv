module register(
    input logic clk,
    input logic rst,
    input logic [6:0] r_idx,
    output logic [3:0] r_val,
    input logic [6:0] w_idx,
    input logic [3:0] w_val,
    input logic we
);

logic [3:0] mem [0:127];

assign r_val = mem[r_idx];

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        for (int i = 0; i < 128; i++) begin
            mem[i] <= 4'b0;
        end
    end else if (we) begin
        mem[w_idx] <= w_val;
    end
end

endmodule
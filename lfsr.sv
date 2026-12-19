module lfsr(
    input logic clk,
    input logic rst,
    input logic en,
    input logic [15:0] seed,
    output logic [3:0] random_val
);

logic [15:0] shift_reg;
logic feedback;

assign feedback = shift_reg[15] ^ shift_reg[13] ^ shift_reg[12] ^ shift_reg[10];
assign random_val = shift_reg[3:0];

always_ff @(posedge clk) begin
    if (rst) begin
        shift_reg <= seed;
    end else if (en) begin
        shift_reg <= {shift_reg[14:0], feedback};
    end
end

endmodule
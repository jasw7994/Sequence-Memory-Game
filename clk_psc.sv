module clk_psc #(
    parameter integer CYCLES = 100_000_000
)(
    input logic clk,
    input logic rst,
    input logic en,
    output logic tick
);

logic [26:0] counter;

always_ff @(posedge clk) begin
    if (rst || !en) begin
        counter <= 27'd0;
        tick <= 1'b0;
    end else if (counter == CYCLES - 1) begin
        counter <= 27'd0;
        tick <= 1'b1;
    end else begin
        counter <= counter + 1'b1;
        tick <= 1'b0;
    end
end

endmodule
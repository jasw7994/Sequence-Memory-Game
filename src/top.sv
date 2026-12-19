module top #(
    parameter integer TIMER_CYCLES = 100_000_000
)(
    input logic clk,
    input logic btnC,
    input logic [15:0] sw,

    output logic [15:0] led,
    output logic [6:0] seg,
    output logic [3:0] an,
    output logic dp
);

logic [15:0] seed_counter = 16'd1;

always_ff @(posedge clk) begin
    if (seed_counter == 16'b1111111111111111) begin
        seed_counter <= 16'd1;
    end else begin
        seed_counter <= seed_counter + 1'b1;
    end
end

logic [3:0] random_val;
logic [3:0] r_val;

logic [6:0] index;
logic we;

logic timer_en;
logic tick;

logic [7:0] score;
logic display_en;

clk_psc #(
    .CYCLES(TIMER_CYCLES)
) timer (
    .clk(clk),
    .rst(btnC),
    .en(timer_en),
    .tick(tick)
);

lfsr juliusRandle (
    .clk(clk),
    .rst(btnC),
    .en(we),
    .seed(seed_counter),
    .random_val(random_val)
);

register secant (
    .clk(clk),
    .rst(btnC),
    .r_idx(index),
    .r_val(r_val),
    .w_idx(index),
    .w_val(random_val),
    .we(we)
);

game_fsm gameisgame (
    .clk(clk),
    .rst(btnC),
    .sw(sw),
    .r_val(r_val),
    .tick(tick),
    .index(index),
    .we(we),
    .timer_en(timer_en),
    .led(led),
    .score(score),
    .display_en(display_en)
);

display discgolf (
    .clk(clk),
    .rst(btnC),
    .en(display_en),
    .score(score),
    .seg(seg),
    .an(an),
    .dp(dp)
);

endmodule
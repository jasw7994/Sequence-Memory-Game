module display(
    input logic clk,
    input logic rst,
    input logic en,
    input logic [7:0] score,

    output logic [6:0] seg,
    output logic [3:0] an,
    output logic dp
);

logic [16:0] counter = 0;

logic [3:0] ones;
logic [3:0] tens;
logic [3:0] hundreds;
logic [3:0] digit;

assign ones = score % 10;
assign tens = (score / 10) % 10;
assign hundreds = score / 100;

always_ff @(posedge clk) begin
    if (rst) begin
        counter <= 17'd0;
    end else begin
        counter <= counter + 1'b1;
    end
end

always_comb begin
    an = 4'b1111;
    digit = 4'd0;
    dp = 1'b1;

    if (en) begin
        case (counter[16:15])

            2'b00: begin
                an = 4'b1110;
                digit = ones;
            end

            2'b01: begin
                if (score >= 10) begin
                    an = 4'b1101;
                    digit = tens;
                end
            end

            2'b10: begin
                if (score >= 100) begin
                    an = 4'b1011;
                    digit = hundreds;
                end
            end

            default: begin
                an = 4'b1111;
            end

        endcase
    end

    case (digit)
        4'd0: seg = 7'b1000000;
        4'd1: seg = 7'b1111001;
        4'd2: seg = 7'b0100100;
        4'd3: seg = 7'b0110000;
        4'd4: seg = 7'b0011001;
        4'd5: seg = 7'b0010010;
        4'd6: seg = 7'b0000010;
        4'd7: seg = 7'b1111000;
        4'd8: seg = 7'b0000000;
        4'd9: seg = 7'b0010000;

        default: seg = 7'b1111111;
    endcase

    if (an == 4'b1111) begin
        seg = 7'b1111111;
    end
end

endmodule
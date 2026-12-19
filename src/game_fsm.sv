module game_fsm (
    input logic clk,
    input logic rst,
    input logic [15:0] sw,
    input logic [3:0] r_val,
    input logic tick,

    output logic [6:0] index,
    output logic we,
    output logic timer_en,
    output logic [15:0] led,
    output logic [7:0] score,
    output logic display_en
);

typedef enum logic [2:0] {
    IDLE,
    FILL,
    LIGHT_ON,
    LIGHT_OFF,
    PLAY,
    LOSE
} state_t;

state_t state = IDLE;

logic [7:0] round_length;
logic released;
logic correct_pending;

always_ff @(posedge clk) begin
    if (rst) begin
        state <= FILL;
        index <= 7'd0;
        round_length <= 8'd1;
        score <= 8'd0;
        released <= 1'b0;
        correct_pending <= 1'b0;
    end else begin
        case (state)

            IDLE: begin
                index <= 7'd0;
                round_length <= 8'd1;
                score <= 8'd0;
                released <= 1'b0;
                correct_pending <= 1'b0;
            end

            FILL: begin
                if (index == 7'd127) begin
                    index <= 7'd0;
                    state <= LIGHT_ON;
                end else begin
                    index <= index + 1'b1;
                end
            end

            LIGHT_ON: begin
                if (tick) begin
                    state <= LIGHT_OFF;
                end
            end

            LIGHT_OFF: begin
                if (tick) begin
                    if ({1'b0, index} == round_length - 8'd1) begin
                        index <= 7'd0;
                        released <= 1'b0;
                        correct_pending <= 1'b0;
                        state <= PLAY;
                    end else begin
                        index <= index + 1'b1;
                        state <= LIGHT_ON;
                    end
                end
            end

            PLAY: begin

                if (correct_pending) begin

                    if (sw == 16'd0) begin
                        correct_pending <= 1'b0;
                        released <= 1'b1;

                        if ({1'b0, index} == round_length - 8'd1) begin
                            score <= score + 1'b1;
                            index <= 7'd0;

                            if (round_length == 8'd128) begin
                                state <= LOSE;
                            end else begin
                                round_length <= round_length + 1'b1;
                                state <= LIGHT_ON;
                            end

                        end else begin
                            index <= index + 1'b1;
                        end

                    end else if (sw != (16'b1 << r_val)) begin
                        state <= LOSE;
                    end

                end else if (sw == 16'd0) begin
                    released <= 1'b1;

                end else if (released) begin
                    released <= 1'b0;

                    if (sw == (16'b1 << r_val)) begin
                        correct_pending <= 1'b1;
                    end else begin
                        state <= LOSE;
                    end
                end
            end

            LOSE: begin
                state <= LOSE;
            end

            default: begin
                state <= IDLE;
            end

        endcase
    end
end

always_comb begin
    we = 1'b0;
    timer_en = 1'b0;
    led = 16'd0;
    display_en = 1'b0;

    if (!rst) begin
        case (state)

            IDLE: begin
                led = 16'd0;
            end

            FILL: begin
                we = 1'b1;
            end

            LIGHT_ON: begin
                timer_en = 1'b1;
                led = 16'b1 << r_val;
            end

            LIGHT_OFF: begin
                timer_en = 1'b1;
            end

            PLAY: begin
                led = sw;
            end

            LOSE: begin
                display_en = 1'b1;
            end

            default: begin
                we = 1'b0;
            end

        endcase
    end
end

endmodule
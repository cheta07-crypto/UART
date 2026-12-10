`timescale 1ns / 1ps

module uart_rx(
    input clk,
    input reset,
    input rx,               // Renamed from tx to rx for clarity (incoming line)
    output reg [7:0] data,
    output reg error
);

    // State parameters (2-bit width matching state registers)
    localparam IDLE  = 2'b00,
               START = 2'b01,
               DATA  = 2'b10,
               STOP  = 2'b11;

    localparam BAUD_MAX = 14'd10416; // 100MHz / 9600 baud
    localparam HALF_MAX = 14'd5208;

    reg [1:0] state, next_state;
    reg [13:0] baud_cnt;
    reg [2:0]  bit_idx;

    // 1. Sequential State Register
    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end

    // 2. Combinational Next-State Logic
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (!rx) next_state = START;
            end
            START: begin
                if (baud_cnt == HALF_MAX)
                    next_state = (!rx) ? DATA : IDLE; // Verify start bit is still low
            end
            DATA: begin
                if ((baud_cnt == BAUD_MAX) && (bit_idx == 3'd7))
                    next_state = STOP;
            end
            STOP: begin
                if (baud_cnt == BAUD_MAX)
                    next_state = IDLE;
            end
        endcase
    end

    // 3. Sequential Datapath (Counters, Data Sampling, Error Flag)
    always @(posedge clk) begin
        if (reset) begin
            baud_cnt <= 14'd0;
            bit_idx  <= 3'd0;
            data     <= 8'd0;
            error    <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    baud_cnt <= 14'd0;
                    bit_idx  <= 3'd0;
                    if (!rx) error <= 1'b0; // Clear previous error on new frame
                end

                START: begin
                    if (baud_cnt == HALF_MAX)
                        baud_cnt <= 14'd0; // Reset so DATA counts full periods from center
                    else
                        baud_cnt <= baud_cnt + 1'b1;
                end

                DATA: begin
                    if (baud_cnt == BAUD_MAX) begin
                        baud_cnt      <= 14'd0;
                        data[bit_idx] <= rx; // Sample at the center of the bit
                        bit_idx       <= bit_idx + 1'b1;
                    end else begin
                        baud_cnt <= baud_cnt + 1'b1;
                    end
                end

                STOP: begin
                    if (baud_cnt == BAUD_MAX) begin
                        baud_cnt <= 14'd0;
                        error    <= ~rx; // Stop bit must be 1; if 0, framing error
                    end else begin
                        baud_cnt <= baud_cnt + 1'b1;
                    end
                end
            endcase
        end
    end

endmodule
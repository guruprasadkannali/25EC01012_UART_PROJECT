// UART receiver: 8 data bits, no parity, 1 stop bit (8-N-1)
// Uses a 16x baud enable and samples near the middle of each bit.
module uart_receiver (
    input clk,
    input rst,
    input baud16_en,
    input rx,
    output reg [7:0] data_out,
    output reg rdy
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [3:0] sample_count;
    reg [2:0] bit_count;
    reg [7:0] data_reg;

    // Synchronize asynchronous UART input to the FPGA clock.
    reg rx_sync1, rx_sync2;

    always @(posedge clk) begin
        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state        <= IDLE;
            sample_count <= 4'd0;
            bit_count    <= 3'd0;
            data_reg     <= 8'd0;
            data_out     <= 8'd0;
            rdy          <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    sample_count <= 4'd0;
                    bit_count    <= 3'd0;
                    if (baud16_en && (rx_sync2 == 1'b0)) begin
                        state        <= START;
                        sample_count <= 4'd0;
                        rdy          <= 1'b0;
                    end
                end

                START: begin
                    if (baud16_en) begin
                        if (sample_count == 4'd7) begin
                            // Confirm start bit at its midpoint.
                            if (rx_sync2 == 1'b0) begin
                                state        <= DATA;
                                sample_count <= 4'd0;
                                bit_count    <= 3'd0;
                            end else begin
                                state <= IDLE; // false start
                            end
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end
                end

                DATA: begin
                    if (baud16_en) begin
                        if (sample_count == 4'd15) begin
                            sample_count <= 4'd0;
                            data_reg[bit_count] <= rx_sync2;
                            if (bit_count == 3'd7) begin
                                bit_count <= 3'd0;
                                state <= STOP;
                            end else begin
                                bit_count <= bit_count + 1'b1;
                            end
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    if (baud16_en) begin
                        if (sample_count == 4'd15) begin
                            sample_count <= 4'd0;
                            data_out <= data_reg;
                            rdy <= 1'b1;
                            state <= IDLE;
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule

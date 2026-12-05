// UART transmitter: 8 data bits, no parity, 1 stop bit (8-N-1)
module uart_transmitter (
    input clk,
    input rst,
    input baud_en,
    input wr_en,
    input [7:0] data_in,
    output reg tx,
    output reg busy
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [7:0] data_reg;
    reg [2:0] bit_count;

    always @(posedge clk) begin
        if (rst) begin
            state     <= IDLE;
            data_reg  <= 8'd0;
            bit_count <= 3'd0;
            tx        <= 1'b1; // UART line is idle high
            busy      <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    tx   <= 1'b1;
                    busy <= 1'b0;
                    if (wr_en) begin
                        data_reg  <= data_in;
                        bit_count <= 3'd0;
                        busy      <= 1'b1;
                        state     <= START;
                    end
                end

                START: begin
                    busy <= 1'b1;
                    if (baud_en) begin
                        tx    <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    busy <= 1'b1;
                    if (baud_en) begin
                        tx <= data_reg[bit_count];
                        if (bit_count == 3'd7) begin
                            bit_count <= 3'd0;
                            state <= STOP;
                        end else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    busy <= 1'b1;
                    if (baud_en) begin
                        tx    <= 1'b1;
                        state <= IDLE;
                        busy  <= 1'b0;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                    busy  <= 1'b0;
                end
            endcase
        end
    end
endmodule

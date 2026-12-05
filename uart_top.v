// Top module: independent UART receive and transmit paths.
// Laptop -> FPGA: uart_rx, received byte shown on LEDs.
// FPGA -> Laptop: switches provide byte; press send to transmit.
module uart_top (
    input clk,
    input rst,
    input uart_rx,
    input [7:0] sw,
    input send,

    output uart_tx,
    output [7:0] led,
    output rdy,
    output busy
);

    wire tx_baud_en;
    wire rx_baud16_en;
    wire tx_busy;

    reg send_sync1;
    reg send_sync2;
    reg send_prev;
    reg tx_wr_en;

    baud_rate_generator BRG (
        .clk(clk),
        .rst(rst),
        .tx_en(tx_baud_en),
        .rx_en(rx_baud16_en)
    );

    uart_receiver RX (
        .clk(clk),
        .rst(rst),
        .baud16_en(rx_baud16_en),
        .rx(uart_rx),
        .data_out(led),
        .rdy(rdy)
    );

    uart_transmitter TX (
        .clk(clk),
        .rst(rst),
        .baud_en(tx_baud_en),
        .wr_en(tx_wr_en),
        .data_in(sw),
        .tx(uart_tx),
        .busy(tx_busy)
    );

    // Synchronize the push button and create one write pulse per press.
    always @(posedge clk) begin
        if (rst) begin
            send_sync1 <= 1'b0;
            send_sync2 <= 1'b0;
            send_prev  <= 1'b0;
            tx_wr_en   <= 1'b0;
        end else begin
            send_sync1 <= send;
            send_sync2 <= send_sync1;
            send_prev  <= send_sync2;
            tx_wr_en   <= 1'b0;

            if (send_sync2 && !send_prev && !tx_busy)
                tx_wr_en <= 1'b1;
        end
    end

    assign busy = tx_busy;

endmodule

// Baud rate generator for Basys 3 (100 MHz)
// TX enable: 1 pulse per bit (115200 baud)
// RX enable: 16 pulses per bit (16x oversampling)
module baud_rate_generator (
    input clk,
    input rst,
    output reg tx_en,
    output reg rx_en
);

    // 100 MHz / 115200 ~= 868 clocks per TX bit
    // 100 MHz / (115200 * 16) ~= 54 clocks per RX sample
    reg [9:0] tx_count;
    reg [5:0] rx_count;

    always @(posedge clk) begin
        if (rst) begin
            tx_count <= 10'd0;
            rx_count <= 6'd0;
            tx_en    <= 1'b0;
            rx_en    <= 1'b0;
        end else begin
            // TX baud enable
            if (tx_count == 10'd867) begin
                tx_count <= 10'd0;
                tx_en    <= 1'b1;
            end else begin
                tx_count <= tx_count + 1'b1;
                tx_en    <= 1'b0;
            end

            // RX 16x baud enable
            if (rx_count == 6'd53) begin
                rx_count <= 6'd0;
                rx_en    <= 1'b1;
            end else begin
                rx_count <= rx_count + 1'b1;
                rx_en    <= 1'b0;
            end
        end
    end
endmodule

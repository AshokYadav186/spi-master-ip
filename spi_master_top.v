module spi_master_top (
    input  wire       clk,
    input  wire       rst_n,

    // Processor / Bus Interface
    input  wire [3:0] addr,
    input  wire       wr_en,
    input  wire       rd_en,
    input  wire [7:0] wdata,
    output wire [7:0] rdata,

    // External SPI Pins
    output wire       sclk,
    output wire       cs_n,
    output wire       mosi,
    input  wire       miso
);

    wire       start;
    wire       dft_loopback;
    wire [7:0] clk_div;
    wire [7:0] tx_data;
    wire [7:0] rx_data;
    wire       busy;
    wire       done;

    spi_regs u_regs (
        .clk          (clk),
        .rst_n        (rst_n),
        .addr         (addr),
        .wr_en        (wr_en),
        .rd_en        (rd_en),
        .wdata        (wdata),
        .rdata        (rdata),
        .start        (start),
        .dft_loopback (dft_loopback),
        .clk_div      (clk_div),
        .tx_data      (tx_data),
        .rx_data      (rx_data),
        .busy         (busy),
        .done         (done)
    );

    spi_core u_core (
        .clk          (clk),
        .rst_n        (rst_n),
        .start        (start),
        .dft_loopback (dft_loopback),
        .clk_div      (clk_div),
        .tx_data      (tx_data),
        .rx_data      (rx_data),
        .busy         (busy),
        .done         (done),
        .sclk         (sclk),
        .cs_n         (cs_n),
        .mosi         (mosi),
        .miso         (miso)
    );

endmodule

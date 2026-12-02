module spi_regs (
    input  wire       clk,
    input  wire       rst_n,

    // Simple Memory-Mapped Bus Interface
    input  wire [3:0] addr,      // Register byte address
    input  wire       wr_en,     // Write enable
    input  wire       rd_en,     // Read enable
    input  wire [7:0] wdata,     // Write data
    output reg  [7:0] rdata,     // Read data

    // Control & Data Signals to/from spi_core
    output reg        start,
    output reg        dft_loopback,
    output reg  [7:0] clk_div,
    output reg  [7:0] tx_data,
    input  wire [7:0] rx_data,
    input  wire       busy,
    input  wire       done
);

    // Address Map:
    // 0x0 : CTRL   [bit 0: start (self-clearing), bit 1: dft_loopback]
    // 0x4 : DIV    [7:0] clock divider
    // 0x8 : TXDATA [7:0] transmit byte
    // 0xC : RXDATA [7:0] received byte (Read-Only)
    // 0xD : STATUS [bit 0: busy, bit 1: done_flag (cleared on read)]

    reg done_sticky;

    always @(posedge clk) begin
        if (!rst_n) begin
            start        <= 1'b0;
            dft_loopback <= 1'b0;
            clk_div      <= 8'd2;
            tx_data      <= 8'd0;
            done_sticky  <= 1'b0;
        end else begin
            start <= 1'b0; // Auto-clear start pulse

            if (done)
                done_sticky <= 1'b1;

            if (wr_en) begin
                case (addr)
                    4'h0: begin
                        start        <= wdata[0];
                        dft_loopback <= wdata[1];
                    end
                    4'h4: clk_div <= wdata;
                    4'h8: tx_data <= wdata;
                    default: ;
                endcase
            end

            // Clear sticky done flag when STATUS is read
            if (rd_en && (addr == 4'hD))
                done_sticky <= 1'b0;
        end
    end

    always @(*) begin
        case (addr)
            4'h0:    rdata = {6'd0, dft_loopback, 1'b0};
            4'h4:    rdata = clk_div;
            4'h8:    rdata = tx_data;
            4'hC:    rdata = rx_data;
            4'hD:    rdata = {6'd0, done_sticky, busy};
            default: rdata = 8'h00;
        endcase
    end

endmodule

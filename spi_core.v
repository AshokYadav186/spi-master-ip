module spi_core (
    input  wire       clk,          // System clock
    input  wire       rst_n,        // Active-low synchronous reset
    input  wire       start,        // Pulse to begin 8-bit transfer
    input  wire       dft_loopback, // DFT mode: 1 = internal MOSI->MISO loopback
    input  wire [7:0] clk_div,      // Baud rate divider value
    input  wire [7:0] tx_data,      // Byte to transmit
    output reg  [7:0] rx_data,      // Received byte
    output reg        busy,         // 1 while transfer is active
    output reg        done,         // 1-cycle pulse when transfer completes

    // External SPI Pins
    output reg        sclk,         // Serial clock to slave
    output reg        cs_n,         // Active-low chip select
    output wire       mosi,         // Master Out Slave In
    input  wire       miso          // Master In Slave Out
);

    // FSM State Encoding
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam SHIFT = 2'b10;
    localparam DONE  = 2'b11;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [7:0] clk_cnt;
    reg [2:0] bit_cnt;

    // ---------------------------------------------------------
    // 1. DFT Mux & CDC 2-Flip-Flop Synchronizer on MISO
    // ---------------------------------------------------------
    wire miso_muxed;
    reg  miso_sync1, miso_sync2;

    // In DFT mode, loop MOSI directly back to MISO internally
    assign miso_muxed = dft_loopback ? mosi : miso;

    // 2-FF synchronizer prevents metastability from external slave input
    always @(posedge clk) begin
        if (!rst_n) begin
            miso_sync1 <= 1'b0;
            miso_sync2 <= 1'b0;
        end else begin
            miso_sync1 <= miso_muxed;
            miso_sync2 <= miso_sync1;
        end
    end

    // Drive MSB of shift register onto MOSI
    assign mosi = shift_reg[7];

    // ---------------------------------------------------------
    // 2. Low-Power Clock Gating Enable & Baud Divider
    // ---------------------------------------------------------
    // Counter only toggles when core is active (saves dynamic power in IDLE)
    wire baud_clk_en = (state == SHIFT);
    wire baud_tick   = baud_clk_en && (clk_cnt == clk_div);

    always @(posedge clk) begin
        if (!rst_n || !baud_clk_en) begin
            clk_cnt <= 8'd0;
        end else if (baud_tick) begin
            clk_cnt <= 8'd0;
        end else begin
            clk_cnt <= clk_cnt + 8'd1;
        end
    end

    // ---------------------------------------------------------
    // 3. Main SPI Control & Shift FSM (SPI Mode 0: CPOL=0, CPHA=0)
    // ---------------------------------------------------------
    always @(posedge clk) begin
        if (!rst_n) begin
            state     <= IDLE;
            cs_n      <= 1'b1;
            sclk      <= 1'b0;
            busy      <= 1'b0;
            done      <= 1'b0;
            bit_cnt   <= 3'd0;
            shift_reg <= 8'd0;
            rx_data   <= 8'd0;
        end else begin
            done <= 1'b0; // Default single-cycle pulse

            case (state)
                IDLE: begin
                    cs_n <= 1'b1;
                    sclk <= 1'b0;
                    busy <= 1'b0;
                    if (start) begin
                        shift_reg <= tx_data;
                        busy      <= 1'b1;
                        state     <= START;
                    end
                end

                START: begin
                    cs_n    <= 1'b0; // Assert chip select low
                    bit_cnt <= 3'd0;
                    state   <= SHIFT;
                end

                SHIFT: begin
                    if (baud_tick) begin
                        sclk <= ~sclk; // Toggle SCLK every half-period

                        if (sclk == 1'b0) begin
                            // Rising edge of SCLK (0 -> 1): Sample MISO
                            shift_reg <= {shift_reg[6:0], miso_sync2};
                        end else begin
                            // Falling edge of SCLK (1 -> 0): Shift next MOSI bit
                            if (bit_cnt == 3'd7) begin
                                state <= DONE;
                            end else begin
                                bit_cnt <= bit_cnt + 3'd1;
                            end
                        end
                    end
                end

                DONE: begin
                    cs_n    <= 1'b1;      // Deassert chip select
                    sclk    <= 1'b0;
                    busy    <= 1'b0;
                    done    <= 1'b1;      // Signal completion to register block
                    rx_data <= shift_reg; // Latch received byte
                    state   <= IDLE;
                end
            endcase
        end
    end

endmodule

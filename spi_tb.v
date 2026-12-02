`timescale 1ns / 1ps

module spi_tb;

    reg        clk;
    reg        rst_n;
    reg  [3:0] addr;
    reg        wr_en;
    reg        rd_en;
    reg  [7:0] wdata;
    wire [7:0] rdata;

    wire       sclk;
    wire       cs_n;
    wire       mosi;
    wire       miso;

    // External loopback wire for Test 1
    assign miso = mosi;

    spi_master_top dut (
        .clk   (clk),
        .rst_n (rst_n),
        .addr  (addr),
        .wr_en (wr_en),
        .rd_en (rd_en),
        .wdata (wdata),
        .rdata (rdata),
        .sclk  (sclk),
        .cs_n  (cs_n),
        .mosi  (mosi),
        .miso  (miso)
    );

    // 100 MHz System Clock (10ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    task bus_write(input [3:0] reg_addr, input [7:0] data);
        begin
            @(posedge clk);
            addr  <= reg_addr;
            wdata <= data;
            wr_en <= 1'b1;
            rd_en <= 1'b0;
            @(posedge clk);
            wr_en <= 1'b0;
        end
    endtask

    task bus_read(input [3:0] reg_addr);
        begin
            @(posedge clk);
            addr  <= reg_addr;
            wr_en <= 1'b0;
            rd_en <= 1'b1;
            @(posedge clk);
            rd_en <= 1'b0;
        end
    endtask

    initial begin
        $dumpfile("spi_sim.vcd");
        $dumpvars(0, spi_tb);

        rst_n = 0;
        addr  = 0;
        wr_en = 0;
        rd_en = 0;
        wdata = 0;
        #30 rst_n = 1;

        // TEST 1: External Loopback Transfer (0xA5)
        bus_write(4'h4, 8'd2);      // Set CLK_DIV = 2
        bus_write(4'h8, 8'hA5);     // Write 0xA5 to TXDATA
        bus_write(4'h0, 8'h01);     // Start transfer (DFT = 0)

        #600;
        bus_read(4'hC);             // Read RXDATA
        #1;
        if (rdata === 8'hA5)
            $display("PASS [TEST 1 - Normal Transfer]: Sent 0xA5, Received 0x%h", rdata);
        else
            $display("FAIL [TEST 1 - Normal Transfer]: Expected 0xA5, Got 0x%h", rdata);

        // TEST 2: Internal DFT Loopback Transfer (0x3C)
        bus_write(4'h8, 8'h3C);     // Write 0x3C to TXDATA
        bus_write(4'h0, 8'h03);     // Start transfer + DFT Loopback Enable (bit 1 = 1)

        #600;
        bus_read(4'hC);             // Read RXDATA
        #1;
        if (rdata === 8'h3C)
            $display("PASS [TEST 2 - DFT Loopback]: Sent 0x3C, Received 0x%h", rdata);
        else
            $display("FAIL [TEST 2 - DFT Loopback]: Expected 0x3C, Got 0x%h", rdata);

        #50 $finish;
    end

endmodule

# Low-Power Memory-Mapped SPI Master IP Core

A synthesizable **SPI Master IP (Mode 0: CPOL=0, CPHA=0)** implemented in Verilog HDL featuring a memory-mapped register interface, clock-gating power optimization, 2-flip-flop CDC synchronization, and Design-for-Test (DFT) loopback capability.

## Architecture Overview

```text
                  +---------------------------------------------------+
                  |                  spi_master_top                   |
                  |                                                   |
addr[3:0] ------->|  +------------+   start, clk_div   +-----------+  |------> sclk
wdata[7:0] ------>|  |            |   tx_data, dft     |           |  |------> cs_n
wr_en, rd_en ---->|  |  spi_regs  |------------------->|  spi_core |  |------> mosi
rdata[7:0] <------|  |            |<-------------------|           |  |<------ miso
                  |  +------------+   rx_data, busy,   +-----------+  |
                  |                   done                            |
                  +---------------------------------------------------+

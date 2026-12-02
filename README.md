# Low-Power Memory-Mapped SPI Master IP Core

A synthesizable **SPI Master IP (Mode 0: CPOL=0, CPHA=0)** implemented in Verilog HDL featuring a memory-mapped register interface, clock-gating power optimization, 2-flip-flop CDC synchronization, and Design-for-Test (DFT) loopback capability.

## Architecture Overview

```text
                  +---------------------------------------------------+
                  |                  spi_master_top                   |
                  |                                                   |
addr[3:0] ------->|  +------------+   start, clk_div   +-----------+  |------> sclk
wdata[7:0] ----->|  |            |   tx_data, dft     |           |  |------> cs_n
wr_en, rd_en --->|  |  spi_regs  |------------------->|  spi_core |  |------> mosi
rdata[7:0] <-----|  |            |<-------------------|           |  |<------ miso
                  |  +------------+   rx_data, busy,   +-----------+  |
                  |                   done                            |
                  +---------------------------------------------------+
```

## Memory-Mapped Register Map

| Offset | Register | Access | Description |
|:------:|:--------:|:------:|:------------|
| `0x0` | `CTRL` | R/W | Bit [0]: Start transfer (self-clearing).<br>Bit [1]: DFT internal loopback enable. |
| `0x4` | `DIV` | R/W | 8-bit SCLK baud-rate clock divider. |
| `0x8` | `TXDATA` | R/W | 8-bit transmit data byte. |
| `0xC` | `RXDATA` | RO | 8-bit received data byte. |
| `0xD` | `STATUS` | RO | Bit [0]: Core `busy` flag.<br>Bit [1]: Sticky `done` flag (cleared on read). |

## Key Design Features

- **4-State Control FSM:** `IDLE -> START -> SHIFT -> DONE` state machine managing `cs_n` framing and MSB-first serial shifting.
- **CDC Protection:** 2-stage flip-flop synchronizer (`miso_sync1`, `miso_sync2`) on `MISO` to prevent metastability across clock domains.
- **Low-Power Design:** Clock-gating enable (`baud_clk_en = (state == SHIFT)`) holds the baud counter static during idle states to reduce dynamic switching power.

  Dynamic power equation:

  \[
  P_{dyn} = \alpha C V^2 f
  \]

- **Design-for-Test (DFT):** Internal `MOSI`-to-`MISO` loopback mux (`CTRL[1]`) enabling silicon self-test without external slave hardware.

## How to Run Simulation

### Step 1: Run Simulation

```bash
python3 check_sim.py
```

### Step 2: View Waveforms

```bash
gtkwave spi_sim.vcd
```

## Simulation Waveform

The following waveform shows the SPI Master simulation results, including clock generation, chip-select control, serial data transmission, and reception.

![SPI Master Simulation Waveform](waveform.png)

python3 check_sim.py
gtkwave spi_sim.vcd

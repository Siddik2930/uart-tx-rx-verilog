# UART TX / RX in Verilog

UART transmitter and receiver with a loopback testbench.

- Frame: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity
- `CLKS_PER_BIT` = clock frequency / baud rate. Default 87 (10 MHz / 115200). For 100 MHz use 868.

## How to run
Requires Icarus Verilog (GTKWave optional, for waveforms).

    make sim
    make wave

## Tests
Sends 0xA5, 0x3C, 0xFF, 0x00, 0x55 from TX to RX and checks each byte.

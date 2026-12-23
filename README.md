# uart-tx-rx-verilog
Designed UART TX/RX in Verilog with 115200 baud rate (CLKS_PER_BIT=87 @ 100MHz). Verified full loopback transfer for 0xA5, 0x3C, 0xFF, 0x00, 0x55 using self-checking testbench in Icarus Verilog + GTKWave. Frame format: Start(0) + 8 Data bits + Stop(1).

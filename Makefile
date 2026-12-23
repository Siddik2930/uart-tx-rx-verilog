SIM = iverilog
VVP = vvp
RTL = rtl/uart_tx.v rtl/uart_rx.v
TB = tb/uart_tb.v

.PHONY: sim wave clean

sim:
	$(SIM) -o sim.out $(RTL) $(TB)
	$(VVP) sim.out

wave:
	gtkwave uart.vcd

clean:
	rm -f sim.out uart.vcd

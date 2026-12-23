`timescale 1ns/1ps
module uart_tb;
    reg clk = 0, rst = 1, tx_start = 0;
    reg [7:0] tx_data = 0;
    wire tx_line, tx_done, tx_busy;
    wire [7:0] rx_data; wire rx_done;
    integer errors = 0;

    uart_tx #(.CLKS_PER_BIT(87)) u_tx (.clk(clk), .rst(rst), .tx_start(tx_start), .tx_data(tx_data), .tx(tx_line), .tx_done(tx_done), .tx_busy(tx_busy));
    uart_rx #(.CLKS_PER_BIT(87)) u_rx (.clk(clk), .rst(rst), .rx(tx_line), .rx_data(rx_data), .rx_done(rx_done));

    always #50 clk = ~clk;  // 10 MHz

    task send_byte(input [7:0] data);
        begin
            @(negedge clk); tx_data = data; tx_start = 1;
            @(negedge clk); tx_start = 0;
            // rx_done fires before tx_done, so wait for both in parallel
            fork
                @(posedge rx_done);
                @(posedge tx_done);
            join
            if (rx_data === data) $display("[PASS] Sent 0x%h, Received 0x%h", data, rx_data);
            else begin $display("[FAIL] Sent 0x%h, Received 0x%h", data, rx_data); errors = errors + 1; end
            @(negedge clk);
        end
    endtask

    // Watchdog: stop instead of hanging forever
    initial begin
        #2_000_000;
        $display("FAIL: timeout");
        $finish;
    end

    initial begin
        $dumpfile("uart.vcd"); $dumpvars(0, uart_tb);
        #1000; rst = 0; #1000;
        send_byte(8'hA5); send_byte(8'h3C); send_byte(8'hFF);
        send_byte(8'h00); send_byte(8'h55);
        if (errors == 0) $display("PASS: All tests passed");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule

module uart_rx #(parameter CLKS_PER_BIT = 87) (
    input wire clk, input wire rst, input wire rx,
    output reg [7:0] rx_data, output reg rx_done
);
    localparam IDLE=0, START=1, DATA=2, STOP=3, CLEANUP=4;
    reg [2:0] state = IDLE;
    reg [$clog2(CLKS_PER_BIT)-1:0] clk_count = 0;
    reg [2:0] bit_index = 0;
    reg [7:0] rx_data_reg = 0;

    // Two flip-flop synchronizer: rx is asynchronous to clk
    reg rx_meta = 1'b1, rx_sync = 1'b1;
    always @(posedge clk or posedge rst) begin
        if (rst) begin rx_meta <= 1'b1; rx_sync <= 1'b1; end
        else begin rx_meta <= rx; rx_sync <= rx_meta; end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE; rx_data <= 0; rx_done <= 0;
            clk_count <= 0; bit_index <= 0; rx_data_reg <= 0;
        end else begin
            case (state)
                IDLE: begin
                    rx_done <= 0; clk_count <= 0; bit_index <= 0;
                    if (rx_sync == 1'b0) state <= START;
                end
                START: begin
                    if (clk_count == (CLKS_PER_BIT-1)/2) begin
                        clk_count <= 0;
                        state <= (rx_sync == 1'b0) ? DATA : IDLE;
                    end else clk_count <= clk_count + 1;
                end
                DATA: begin
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        rx_data_reg[bit_index] <= rx_sync;
                        if (bit_index < 7) bit_index <= bit_index + 1;
                        else begin bit_index <= 0; state <= STOP; end
                    end
                end
                STOP: begin
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin clk_count <= 0; state <= CLEANUP; end
                end
                CLEANUP: begin rx_data <= rx_data_reg; rx_done <= 1'b1; state <= IDLE; end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

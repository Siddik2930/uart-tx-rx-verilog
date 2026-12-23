module uart_tx #(parameter CLKS_PER_BIT = 87) (
    input wire clk, input wire rst,
    input wire tx_start, input wire [7:0] tx_data,
    output reg tx, output reg tx_done, output reg tx_busy
);
    localparam IDLE=0, START=1, DATA=2, STOP=3, CLEANUP=4;
    reg [2:0] state = IDLE;
    reg [$clog2(CLKS_PER_BIT)-1:0] clk_count = 0;
    reg [2:0] bit_index = 0;
    reg [7:0] tx_data_reg = 0;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE; tx <= 1'b1; tx_done <= 0; tx_busy <= 0;
            clk_count <= 0; bit_index <= 0; tx_data_reg <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1; tx_done <= 0; tx_busy <= 0;
                    if (tx_start) begin
                        tx_data_reg <= tx_data; state <= START; tx_busy <= 1;
                    end
                end
                START: begin
                    tx <= 1'b0;
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin clk_count <= 0; state <= DATA; end
                end
                DATA: begin
                    tx <= tx_data_reg[bit_index];
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        if (bit_index < 7) bit_index <= bit_index + 1;
                        else begin bit_index <= 0; state <= STOP; end
                    end
                end
                STOP: begin
                    tx <= 1'b1;
                    if (clk_count < CLKS_PER_BIT-1) clk_count <= clk_count + 1;
                    else begin clk_count <= 0; state <= CLEANUP; end
                end
                CLEANUP: begin tx_done <= 1'b1; tx_busy <= 0; state <= IDLE; end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

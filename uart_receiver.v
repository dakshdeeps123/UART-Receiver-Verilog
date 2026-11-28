module uart_rx (
    input            clk, rst,        
    input            rx,
    output reg [7:0] data_out,
    output reg       valid_out,
    output reg       frame_error,
    output reg       parity_error
);

    localparam IDLE = 3'd0, START = 3'd1, DATA = 3'd2, PARITY = 3'd3, STOP = 3'd4;

    parameter CLOCKS_PER_TICK = 100000000 / (9600 * 16);   

    reg [2:0] state;
    reg [9:0] baud_tik_cnt;
    reg [7:0] shift_reg;
    reg [3:0] bit_count;
    reg [4:0] tick_count;

    reg rx_s1, rx_s2;
    always @(posedge clk or negedge rst) begin
        if (!rst) begin rx_s1 <= 1; rx_s2 <= 1; end
        else      begin rx_s1 <= rx; rx_s2 <= rx_s1; end
    end

    wire tick = (baud_tik_cnt == CLOCKS_PER_TICK - 1);

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            state        <= IDLE;
            baud_tik_cnt <= 0;
            tick_count   <= 0;
            bit_count    <= 0;
            shift_reg    <= 0;
            data_out     <= 0;
            valid_out    <= 0;
            frame_error  <= 0;
            parity_error <= 0;
        end
        else begin
            valid_out <= 0;                     
            if (state == IDLE || tick) baud_tik_cnt <= 0;
            else                       baud_tik_cnt <= baud_tik_cnt + 1;

            case (state)
                IDLE: begin
                    tick_count <= 0;
                    bit_count  <= 0;
                    if (rx_s2 == 0) state <= START;
                end

                START: if (tick) begin
                    if (tick_count == 7) begin      
                        tick_count <= 0;
                        state <= (rx_s2 == 0) ? DATA : IDLE;   
                    end
                    else tick_count <= tick_count + 1;
                end

                DATA: if (tick) begin
                    if (tick_count == 15) begin      
                        tick_count <= 0;
                        shift_reg  <= {rx_s2, shift_reg[7:1]};   
                        if (bit_count == 7) begin
                            bit_count <= 0;
                            state     <= PARITY;
                        end
                        else bit_count <= bit_count + 1;
                    end
                    else tick_count <= tick_count + 1;
                end

                PARITY: if (tick) begin
                    if (tick_count == 15) begin
                        tick_count   <= 0;
                        parity_error <= ^{shift_reg, rx_s2};
                        state <= STOP;
                    end
                    else tick_count <= tick_count + 1;
                end

                STOP: if (tick) begin
                    if (tick_count == 15) begin
                        tick_count  <= 0;
                        frame_error <= (rx_s2 == 0);   
                        data_out    <= shift_reg;
                        valid_out   <= 1;
                        state       <= IDLE;
                    end
                    else tick_count <= tick_count + 1;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule


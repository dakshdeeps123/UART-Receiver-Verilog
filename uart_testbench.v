`timescale 1ns/1ps

module tb;
parameter delay = 1000_000_000/9600;

reg CLK;
reg RST;
reg RX;
wire [7:0] DATA_OUT;
wire FRAME_ERROR;
wire VALID_OUT;
wire PARITY_ERROR;

always #5 CLK = ~CLK;

initial begin
    CLK = 0;
end

uart_rx u(.clk(CLK), .rst(RST), .rx(RX), .data_out(DATA_OUT),
          .valid_out(VALID_OUT), .frame_error(FRAME_ERROR), .parity_error(PARITY_ERROR));

initial begin
    RST = 0;
    RX  = 1'b1;
    #100;
    RST = 1'b1;

    #delay;
    RX = 1'b0;  #delay;     
    RX = 1'b1;  #delay;     
    RX = 1'b0;  #delay;     
    RX = 1'b1;  #delay;     
    RX = 1'b0;  #delay;     
    RX = 1'b0;  #delay;     
    RX = 1'b1;  #delay;     
    RX = 1'b0;  #delay;     
    RX = 1'b1;  #delay;     

    RX = 1'b0;  #delay;     

    RX = 1'b1;  #delay;     

    RX = 1'b1;  #(2*delay); 

    $finish;
end

initial begin
    $monitor("%0t  valid=%b data=%h perr=%b ferr=%b", $time, VALID_OUT, DATA_OUT, PARITY_ERROR, FRAME_ERROR);
end

endmodule
`timescale 1ns/1ps

module token_bucket #(
  parameter SIGMA = 3,  // max burst length, (token bucket depth)
  parameter RATE  = 5  // one packet every RATE CYCLES
  ) (
    input  wire clk,
    input  wire rst,
    input  wire consume,

    output wire token_available
);

reg [$clog2(SIGMA)-1:0] number_tokens;
reg [$clog2(RATE)-1:0] rate_counter;

always @(posedge clk) begin
  if(rst) begin
    number_tokens <= SIGMA[$clog2(SIGMA)-1:0];
    rate_counter <= 0;
  end else begin
    // Write your code here
  end
end

assign token_available = |number_tokens;

//ASSERTIONS, DO NOT REMOVE
always @(posedge clk) begin
  if(!rst & (consume & !token_available)) begin
    $display("Client attempted to consume from empty token bucket");
    $fatal();
  end
end

endmodule

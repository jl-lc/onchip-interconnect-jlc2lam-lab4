`timescale 1ns/1ps

module client #(
  parameter SIGMA = 3,   // max burst length, (token bucket depth)
  parameter RATE  = 20,  // one packet every RATE CYCLES
  parameter X_W   = 2,  
  parameter Y_W   = 2,  
  parameter D_W   = 28,  
  parameter N_PACKETS = 128  
  ) (
    input  wire clk,
    input  wire rst,
    input  wire i_ack,


    output  wire i_v,
    output wire [X_W-1:0] i_x,
    output wire [Y_W-1:0] i_y,
    output wire [D_W-1:0] i_data,

    //For this lab, this isnt tested, only used when calculating in flight
    //times which isnt relevant for now
    input  wire o_v,
    input  wire [X_W-1:0] o_x,
    input  wire [Y_W-1:0] o_y,
    input  wire [D_W-1:0] o_data
);

`define x [X_W+Y_W+D_W-1 : Y_W+D_W]
`define y [    Y_W+D_W-1 :     D_W]
`define d [        D_W-1 :       0]

    reg [X_W+Y_W+D_W-1:0] packets[N_PACKETS];
    integer cycle_num = 0;
    integer __TEST_trace_fd;
    initial begin
        $readmemh(`PACKET_TRACE_PATH, packets);
        __TEST_trace_fd = $fopen(`TRACE_FILE, "w");
    end

    always @(posedge clk) begin
        if(rst) begin
            cycle_num <= 0;
        end else begin
            cycle_num <= cycle_num + 1;
        end
    end

    wire consume;
    wire token_avail;
    integer packet_num;
    reg waiting_for_ack;
    localparam integer PACKET_NUM = N_PACKETS;
    
    token_bucket #(.SIGMA(SIGMA), .RATE(RATE)) regulator (
        .clk(clk),
        .rst(rst),
        .consume(consume),
        .token_available(token_avail)
    );

    // 1. write combinational assign statement for consume logic.
    // assign consume = token_avail & (~waiting_for_ack | i_ack);
    assign consume = token_avail & (~waiting_for_ack | i_ack) & packet_num < PACKET_NUM;
    
    reg i_v_r;
    reg [X_W-1:0] i_x_r;
    reg [Y_W-1:0] i_y_r;
    reg [D_W-1:0] i_d_r;
    
    always @(posedge clk) begin
        if(rst) begin
            i_v_r <= 0;
            i_x_r <= 0;
            i_y_r <= 0;
            i_d_r <= 0;
            waiting_for_ack <= 0;
            packet_num <= 0;
        end else begin
            // 2. write your sequntial code here
            i_v_r           <= consume ? 1 : i_ack ? 0 : i_v_r;
            i_x_r           <= consume ? packets[packet_num]`x : i_x_r;
            i_y_r           <= consume ? packets[packet_num]`y : i_y_r;
            i_d_r           <= consume ? packets[packet_num]`d : i_d_r;
            waiting_for_ack <= consume ? 1 : i_ack ? 0 : waiting_for_ack;
            packet_num      <= consume ? packet_num + 1 : packet_num;

            // do not delete this section
            if(consume) begin
                $fwrite(__TEST_trace_fd,"A,%0d,%x,%x,%x\n",cycle_num,packets[packet_num]`x,packets[packet_num]`y,packets[packet_num]`d);
            end

            if(i_ack) begin
                $fwrite(__TEST_trace_fd,"S,%0d,%x,%x,%x\n",cycle_num-1,i_x_r,i_y_r,i_d_r);
            end

            if(o_v) begin
                $fwrite(__TEST_trace_fd,"R,%0d,%x,%x,%x\n",cycle_num,o_x,o_y,o_data);
            end
        end
    end
    
    assign i_v = i_v_r;
    assign i_x = i_x_r;
    assign i_y = i_y_r;
    assign i_data = i_d_r;

integer __TEST_trace_in;
initial begin
  __TEST_trace_in = $fopen("state.hex", "w");
  $fwrite(__TEST_trace_in, "cycle_num, packet_data, consume, token_avail, i_ack, i_d_r, i_v_r, waiting_for_ack, packet_num\n");
end

always @(negedge clk) begin
    if(~rst) begin
      // if(consume | i_ack) begin
        $fwrite(__TEST_trace_in, "%0d, %x, %b, %b, %b, %x, %b, %b, %0d\n", cycle_num, packets[packet_num]`d, consume, token_avail, i_ack, i_d_r, i_v_r, waiting_for_ack, packet_num);
      // end
    end
end

endmodule


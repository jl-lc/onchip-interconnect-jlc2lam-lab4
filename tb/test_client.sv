module top #(
    parameter SIGMA = 5,
    parameter RATE = 15,
	parameter X_W   = 2,  
	parameter Y_W   = 2,  
	parameter D_W   = 28,  
	parameter N_PACKETS = 128  
)
(
    input wire clk,
    input wire rst
);

    reg [31:0] delays [`MAX_TEST_DEPTH];
    reg [31:0] cur_delay;

    initial begin
        $readmemh(`DATA_PATH, delays);
    end

//The test gives in acks at certain delays, also could just have random period
//of times where we ack 

    integer test_num = 0;
    assign i_ack = (cur_delay == 0) && i_v;

    always @(posedge clk) begin
        if(rst) begin
            test_num <= 0;
            cur_delay <= delays[0];
        end else begin
            if(test_num == `MAX_TEST_DEPTH - 1) begin
                $finish;
            end

            // As soon as acked, start countdown for time till next ack
            if(i_ack) begin
                cur_delay <= delays[test_num];
                test_num <= test_num + 1;
            end 
            else if(cur_delay > 0) begin
                cur_delay <= cur_delay - 1;
            end

        end
    end

    wire i_ack;
    wire i_v;
    wire [X_W-1:0] i_x;
    wire [Y_W-1:0] i_y;
    wire [D_W-1:0] i_data;

    client #(.SIGMA(SIGMA), .RATE(RATE), .X_W(X_W), .Y_W(Y_W), .D_W(D_W), .N_PACKETS(N_PACKETS))
    cli (
        .clk(clk),
        .rst(rst),
        .i_ack(i_ack),
        .i_v(i_v),
        .i_x(i_x),
        .i_y(i_y),
        .i_data(i_data),
        .o_v(0),
        .o_x(0),
        .o_y(0),
        .o_data(0)
    );

    `ifdef VCD
    initial begin
        $dumpfile(`VCD_FILE);
        $dumpvars;
    end
    `endif

endmodule


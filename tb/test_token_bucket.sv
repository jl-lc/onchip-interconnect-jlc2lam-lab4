module top #(
    parameter SIGMA = 5,
    parameter RATE = 15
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
    wire consume;
    wire token_available;

    integer test_num = 0;
    assign consume = (cur_delay == 0) && token_available;

    always @(posedge clk) begin
        if(rst) begin
            test_num <= 0;
            cur_delay <= delays[0];
        end else begin
            if(test_num == `MAX_TEST_DEPTH - 1) begin
                $finish;
            end

            // As soon as consumed, start countdown for time till next
            // consumption
            if(consume) begin
                cur_delay <= delays[test_num];
                test_num <= test_num + 1;
            end 
            else if(cur_delay > 0) begin
                cur_delay <= cur_delay - 1;
            end

        end
    end

    token_bucket #(.SIGMA(SIGMA), .RATE(RATE))
    regulator (
        .clk(clk),
        .rst(rst),
        .consume(consume),
        .token_available(token_available)
    );

    integer __TEST_trace_fd;
    initial begin
      __TEST_trace_fd = $fopen(`TRACE_FILE, "w");
      $fwrite(__TEST_trace_fd, "token_available\n");
    end

    always @(negedge clk) begin
        if(~rst) begin
            $fwrite(__TEST_trace_fd, "%b\n", token_available);
        end
    end

    `ifdef VCD
    initial begin
        $dumpfile(`VCD_FILE);
        $dumpvars;
    end
    `endif

endmodule


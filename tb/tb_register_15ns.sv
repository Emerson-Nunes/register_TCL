module tb_register;
    parameter               WIDTH       = 8;
    parameter               ASYNC_RESET = 1'b0;
    parameter  [WIDTH-1:0]  RESET_VALUE = 0;
    
    reg              clk;
    reg              rst;
    reg              en;
    reg  [WIDTH-1:0] d;
    wire [WIDTH-1:0] q;

    initial begin
        $shm_open("waves.shm");
        $shm_probe(tb_register, "AS");
    end

    register #(
        .WIDTH(WIDTH), .ASYNC_RESET(ASYNC_RESET), .RESET_VALUE(RESET_VALUE)
    ) dut (
        .clk(clk), .rst(rst), .en(en), .d(d), .q(q)
    );


    initial begin
        clk = 0;
        #5;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 0;
        #15;
        rst = 1;
        en = 0;
        #15;
        
        rst = 0;
        #15;

        d = 8'b00001111;
        #15;

        d = 8'b00001100;
        #15;

        en = 1;
        #15;

        d = 8'b00001111;
        #15;

        d = 8'b00001100;
        #15;

        en = 0;
        #15;

        d = 8'b11111111;
        #15;

        rst = 1;
        #15;

        rst = 0;
        #15;

        d = 8'b11111111;
        #15;

        en = 1;
        #15;

        d = 8'b11111111;
        #15;

        rst = 1;
        #15;

        $finish;
    end

    initial begin
        $monitor("| clk: %b | rst: %b | en: %b | d: %b | q: %b |", clk, rst, en, d, q);
    end

    
endmodule
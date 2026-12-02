module tb_register;
    
    reg              clk;
    reg              rst;
    reg              en;
    reg  [7:0] d;
    wire [7:0] q;

    initial begin
        $shm_open("waves.shm");
        $shm_probe(tb_register, "AS");
    end

    register dut (
        .clk(clk), .rst(rst), .en(en), .d(d), .q(q)
    );


    initial begin
        clk = 0;
        #5;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 0;
        #10;
        rst = 1;
        en = 0;
        #10;
        
        rst = 0;
        #10;

        d = 8'b00001111;
        #10;

        d = 8'b00001100;
        #10;

        en = 1;
        #10;

        d = 8'b00001111;
        #10;

        d = 8'b00001100;
        #10;

        en = 0;
        #10;

        d = 8'b11111111;
        #10;

        rst = 1;
        #10;

        rst = 0;
        #10;

        d = 8'b11111111;
        #10;

        en = 1;
        #10;

        d = 8'b11111111;
        #10;

        rst = 1;
        #10;

        $finish;
    end

    initial begin
        $monitor("| clk: %b | rst: %b | en: %b | d: %b | q: %b |", clk, rst, en, d, q);
    end

    
endmodule
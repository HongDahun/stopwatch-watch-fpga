`timescale 1ns / 1ps

module tb_watch_datapath();
    reg clk;
    reg rst;
    reg [1:0] i_state;
    reg i_btnU_tick;
    reg i_btnD_tick;
    wire [6:0] o_msec;
    wire [5:0] o_sec;
    wire [5:0] o_min;
    wire [4:0] o_hour;


    watch_datapath dut(
        .clk(clk),
        .rst(rst),
        .i_state(i_state),
        .i_btnU_tick(i_btnU_tick),
        .i_btnD_tick(i_btnD_tick),
        .o_msec(o_msec),
        .o_sec(o_sec),
        .o_min(o_min),
        .o_hour(o_hour)
    );

    defparam dut.U_TICK_GEN_100HZ.F_COUNT = 20;

    always #5 clk = ~clk;

    task send_btn;
        input up; // 1: U, 0: D
        begin
            @(negedge clk);
            if (up) begin
                i_btnU_tick = 1;
            end else begin
                i_btnD_tick = 1;
            end
            @(negedge clk);
            i_btnU_tick = 0;
            i_btnD_tick = 0;
            #10;        
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        i_state = 2'b00;
        i_btnU_tick = 0;
        i_btnD_tick = 0;

        #20;
        rst = 0;

        #1000;

        i_state = 2'b01;
        send_btn(1);
        #20;
        send_btn(0);
        #20;

        i_state = 2'b10;
        send_btn(1);
        #20;
        send_btn(0);
        #20;

        i_state = 2'b11;
        send_btn(1);
        #20;
        send_btn(0);
        #50;

        rst = 1;
        #20;
        rst = 0;

        #100;
        $stop;
    end
endmodule

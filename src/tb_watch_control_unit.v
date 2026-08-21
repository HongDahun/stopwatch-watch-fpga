`timescale 1ns / 1ps

module tb_watch_control_unit();
    reg clk;
    reg rst;
    reg sw;
    reg i_btnL;
    reg i_btnR;
    wire [1:0] o_state;

    watch_control_unit dut (
        .clk(clk),
        .rst(rst),
        .sw(sw), 
        .i_btnL(i_btnL), 
        .i_btnR(i_btnR),
        .o_state(o_state)
    );

    always #5 clk = ~clk;

    task press_L;
        begin
            @(negedge clk);
            i_btnL = 1;
            @(negedge clk);
            i_btnL = 0;
            #30;
        end
    endtask

    task press_R;
        begin
            @(negedge clk);
            i_btnR = 1;
            @(negedge clk);
            i_btnR = 0;
            #30;
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        sw = 0;
        i_btnL = 0;
        i_btnR = 0;

        #20;
        rst = 0;

        #30;

        press_L;
        press_L;
        press_L;
        press_L;

        press_R;
        press_R;
        press_R;
        press_R;

        press_L;
        press_L;
        press_R;
        press_R;

        press_L;
        press_L;

        #10;
        sw = 1;
        #30;

        press_L;
        press_R;

        sw = 0;
        #30;
        press_L;

        #100;
        $stop;
    end
endmodule

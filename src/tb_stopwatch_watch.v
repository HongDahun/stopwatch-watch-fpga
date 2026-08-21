`timescale 1ns / 1ps

module tb_stopwatch_watch();

    reg clk, rst; 
    reg btnR, btnL, btnU, btnD;
    reg [2:0] sw;
    wire [3:0] fnd_com;
    wire [7:0] fnd_data;
    wire [1:0] led;

    top_stopwatch_watch dut (
        .clk(clk),
        .rst(rst),
        .btnR(btnR),
        .btnL(btnL),
        .btnD(btnD),
        .btnU(btnU),
        .sw(sw),
        .fnd_data(fnd_data),
        .fnd_com(fnd_com),
        .led(led)
);

    defparam dut.U_INPUT_CTRL.U_DB_R.F_COUNT = 10;
    defparam dut.U_INPUT_CTRL.U_DB_L.F_COUNT = 10;
    defparam dut.U_INPUT_CTRL.U_DB_U.F_COUNT = 10;
    defparam dut.U_INPUT_CTRL.U_DB_D.F_COUNT = 10;
    defparam dut.U_STOPWATCH_DATAPATH.U_TICK_GEN_100HZ.F_COUNT = 20;
    defparam dut.U_WATCH_DATAPATH.U_TICK_GEN_100HZ.F_COUNT = 20;
    
    always #5 clk = ~clk;

    task press_button;
        input [1:0] btn_select; //0:R, 1:L, 2:D, 3:U
        begin
            case (btn_select)
                2'd0: btnR = 1'b1; 
                2'd1: btnL = 1'b1; 
                2'd2: btnD = 1'b1; 
                2'd3: btnU = 1'b1; 
            endcase
            #5000;
            btnR = 0;
            btnL = 0;
            btnD = 0;
            btnU = 0;
            #5000;
        end
    endtask

    initial begin
        // 초기상태 설정
        clk = 0;
        rst = 1;
        btnR = 0;
        btnL = 0;
        btnD = 0;
        btnU = 0;
        sw = 3'b000;

        #100;
        rst = 0;

        // phase 1: 시계 정상 동작
        #2000;
        
        // phase 2: 시계 시간 설정 모드
        press_button(1); //L버튼: SET_SEC모드
        press_button(3); // UP
        press_button(3); // UP

        press_button(1); //SET_MIN모드
        press_button(2); //Down
        press_button(2); //DOWN

        // 역방향 동작
        press_button(0); //R버튼: SET_SEC모드
        press_button(2); // DOWN
        press_button(2); // DOWN  

        press_button(1); //SET_MIN모드
        press_button(3); //UP
        press_button(3); //UP      

        press_button(1); // SET_HOUR모드
        press_button(2); // DOWN
        press_button(2); // DOWN

        press_button(1); // NORMAL 모드
        #1000;

        // phase 3: 스톱워치 모드 동작
        sw = 3'b101;
        #500;
        press_button(0);
        #10000;

        press_button(0);
        #1000;

        press_button(2); //모드전환
        #1000;
        
        press_button(0);
        #5000;

        press_button(0);
        #1000;

        press_button(1);
        #1000;

        sw = 3'b000;
        #1000;
        $stop;
    end



endmodule

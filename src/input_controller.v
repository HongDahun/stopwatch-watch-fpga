`timescale 1ns / 1ps

module in_controller (
    input clk,
    input rst,
    input sw2_enable,
    input btnR,
    input btnL,
    input btnD,
    input btnU,

    output wt_btnR,
    output wt_btnL,
    output wt_btnD,
    output wt_btnU,
    output sw_btnR,
    output sw_btnL,
    output sw_btnD,
    output sw_btnU
);

    button_debounce U_DB_R (
        .clk  (clk),
        .rst  (rst),
        .i_btn(btnR),
        .o_btn(wt_btnR)
    );
    button_debounce U_DB_L (
        .clk  (clk),
        .rst  (rst),
        .i_btn(btnL),
        .o_btn(wt_btnL)
    );
    button_debounce U_DB_D (
        .clk  (clk),
        .rst  (rst),
        .i_btn(btnD),
        .o_btn(wt_btnD)
    );
    button_debounce U_DB_U (
        .clk  (clk),
        .rst  (rst),
        .i_btn(btnU),
        .o_btn(wt_btnU)
    );

    button_router U_ROUTER (
        .enable  (sw2_enable),
        .in_btnR (wt_btnR),
        .in_btnL (wt_btnL),
        .in_btnD (wt_btnD),
        .in_btnU (wt_btnU),
        .out_btnR(sw_btnR),
        .out_btnL(sw_btnL),
        .out_btnD(sw_btnD),
        .out_btnU(sw_btnU)
    );

endmodule


module button_router (
    input enable, 
    input in_btnR,
    input in_btnL,
    input in_btnD,
    input in_btnU,

    output out_btnR,
    output out_btnL,
    output out_btnD,
    output out_btnU
);

    assign out_btnR = (enable) ? in_btnR : 1'b0;
    assign out_btnL = (enable) ? in_btnL : 1'b0;
    assign out_btnD = (enable) ? in_btnD : 1'b0;
    assign out_btnU = (enable) ? in_btnU : 1'b0;

endmodule

module button_debounce (
    input  clk,
    input  rst,
    input  i_btn,
    output o_btn
);

    // clock diver
    // 100Mhz -> 100Khz
    parameter F_COUNT = 100_000_000 / 100_000;
    reg [$clog2(F_COUNT)-1 : 0] r_counter;
    reg clk_100khz;

    always @(posedge clk, posedge rst) begin
        if (rst) begin
            r_counter  <= 0;
            clk_100khz <= 1'b0;
        end else begin
            r_counter <= r_counter + 1'b1;
            if (r_counter == F_COUNT - 1) begin
                r_counter  <= 0;
                clk_100khz <= 1'b1;
            end else begin
                clk_100khz <= 1'b0;
            end
        end
    end

    // syncronizer
    reg [7:0] sync_reg, sync_next;
    wire debounce;
    reg  edge_reg;

    always @(posedge clk, posedge rst) begin
        if (rst) begin
            sync_reg <= 0;
        end else if (clk_100khz) begin
            sync_reg <= sync_next;
        end
    end

    always @(*) begin
        sync_next = {i_btn, sync_reg[7:1]};
    end

    assign debounce = &sync_reg;


    always @(posedge clk, posedge rst) begin
        if (rst) begin
            edge_reg <= 1'b0;
        end else begin
            edge_reg <= debounce;
        end
    end

    assign o_btn = debounce & (~edge_reg);

endmodule

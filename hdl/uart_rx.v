`timescale 1ns / 1ps
`include "uart_common.vh"

module uart_rx#(
    parameter  FPGA_CORE_CLK_HZ = 50_000_000,
    parameter  BAUD_RATE        = 9600,
    parameter  STOP_BITS        = 1,
    parameter  USE_PARITY_BIT   = 0
)(
    input i_sys_clk,
    input i_sys_rst_n,
    input i_rx,

    output reg [`UART_DATA_BITS-1:0] o_data,
    output reg                       o_data_ready_pulse,
    output reg                       o_frame_error,
    output reg                       o_busy
);
    localparam CYCLES_PER_BIT  = FPGA_CORE_CLK_HZ / BAUD_RATE;
    localparam HALF_BIT_CYCLES = CYCLES_PER_BIT / 2;
    localparam LAST_BIT_INDEX  = `UART_DATA_BITS + STOP_BITS + USE_PARITY_BIT;

    reg [13:0]                          clk_count;
    reg [$clog2(`UART_DATA_BITS+2)-1:0] bit_index;
    reg [11:0]                          rx_shift_reg;
    reg [1:0]                           state;
    reg                                 parity_calc;
    reg                                 data_valid_pulse;

    always @(posedge i_sys_clk or negedge i_sys_rst_n) begin
        if (!i_sys_rst_n) begin
            state              <= `UART_FSM_STATE_IDLE;
            clk_count          <= 0;
            bit_index          <= 0;
            rx_shift_reg       <= 0;
            o_data             <= 0;
            o_data_ready_pulse <= 0;
            data_valid_pulse   <= 0;
            o_frame_error      <= 0;
            o_busy             <= 0;
            parity_calc        <= 0;
        end else begin
            o_data_ready_pulse <= 0;

            case (state)
                `UART_FSM_STATE_IDLE: begin
                    o_frame_error <= 0;
                    o_busy        <= 0;

                    if (!i_rx) begin
                        state      <= `UART_FSM_STATE_START;
                        clk_count  <= 0;
                        o_busy     <= 1;
                    end
                end

                `UART_FSM_STATE_START: begin
                    if (clk_count < HALF_BIT_CYCLES) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        if (!i_rx) begin
                            clk_count <= 0;
                            bit_index <= 0;
                            state     <= `UART_FSM_STATE_WORKING;
                        end else begin
                            state     <= `UART_FSM_STATE_IDLE;
                        end
                    end
                end

                `UART_FSM_STATE_WORKING: begin
                    if (clk_count < CYCLES_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count               <= 0;
                        rx_shift_reg[bit_index] <= i_rx;
                        bit_index               <= bit_index + 1;

                        if (USE_PARITY_BIT == 0) begin
                            if (bit_index == `UART_DATA_BITS - 1)
                                state <= `UART_FSM_STATE_STOP;
                        end else begin
                            if (bit_index == `UART_DATA_BITS - 1) begin
                                clk_count   <= 0;
                                parity_calc <= ^rx_shift_reg;
                                
                                if (i_rx != parity_calc) begin
                                    o_frame_error <= 1;
                                end

                                state <= `UART_FSM_STATE_STOP;
                            end
                        end
                    end
                end

                `UART_FSM_STATE_STOP: begin
                    if (clk_count < CYCLES_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
 
                        if (i_rx != 1'b1)
                            o_frame_error <= 1;

                        o_data             <= rx_shift_reg[`UART_DATA_BITS-1:0];
                        o_data_ready_pulse <= 1;
                        o_busy             <= 0;
                        state              <= `UART_FSM_STATE_IDLE;
                    end
                end
            endcase
        end
    end
endmodule
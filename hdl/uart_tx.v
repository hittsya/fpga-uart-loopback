`timescale 1ns / 1ps
`include "uart_common.vh"

module uart_tx#(
    parameter  FPGA_CORE_CLK_HZ = 50_000_000,
    parameter  BAUD_RATE        = 9600,
    parameter  STOP_BITS        = 1,
    parameter  USE_PARITY_BIT   = 0
)(
    input                       i_sys_clk,
    input                       i_sys_rst_n,
    input [`UART_DATA_BITS-1:0] i_data,
    input                       i_tx_burst_start,
    
    output reg o_tx,
    output reg o_busy
);    
    localparam CYCLES_PER_BIT = FPGA_CORE_CLK_HZ / BAUD_RATE;
    localparam LAST_BIT_INDEX = `UART_DATA_BITS + STOP_BITS + USE_PARITY_BIT;

    reg [3:0 ] bit_index;
    reg [13:0] clk_count;
    reg [11:0] tx_buffer_shift;
    reg [1:0 ] state;
    
    always @(posedge i_sys_clk or negedge i_sys_rst_n) begin
        if (!i_sys_rst_n) begin
            state      <= `UART_FSM_STATE_IDLE;
            o_tx       <= 1'b1;
            o_busy     <= 1'b0;
            clk_count  <= 0;
            bit_index  <= 0;
        end else begin
            case (state)
                `UART_FSM_STATE_IDLE: begin
                    o_tx   <= 1'b1;
                    o_busy <= 1'b0;
                    
                    if (i_tx_burst_start) begin
                        tx_buffer_shift <= { 1'b1, 1'b1, ^i_data, i_data, 1'b0};
                        o_busy          <= 1'b1;
                        state           <= `UART_FSM_STATE_START;
                        clk_count       <= 0;
                        bit_index       <= 0;
                    end        
                end
                
                `UART_FSM_STATE_START: begin
                    o_tx <= tx_buffer_shift[0];
                    
                    if (clk_count < CYCLES_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count       <= 0;
                        bit_index       <= bit_index + 1;
                        tx_buffer_shift <= tx_buffer_shift >> 1;
                        
                        if (bit_index == `UART_DATA_BITS && !USE_PARITY_BIT) begin
                            tx_buffer_shift <= tx_buffer_shift >> 1;
                        end

                        if (bit_index == LAST_BIT_INDEX) begin
                            state <= `UART_FSM_STATE_STOP;
                        end
                    end
                end
                
                `UART_FSM_STATE_STOP: begin
                    o_tx <= 1'b1;
                   
                    if (clk_count < CYCLES_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        bit_index <= 1;
                        clk_count <= 0;
                        state     <= `UART_FSM_STATE_IDLE;
                        o_busy    <= 0;
                    end
                end
            endcase
        end
    end
endmodule

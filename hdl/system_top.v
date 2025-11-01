`timescale 1ns / 1ps
`include "uart_common.vh"

module system_top(
    input i_sys_clk,
    input i_sys_rst_n,
    input i_uart_rx,
    
    output o_uart_tx,
    output o_uart_led_tx,    
    output o_uart_led_rx
);
    localparam CORE_CLK_HZ      = 50_000_000;
    localparam UART_BAUD_RATE   = 19200;
    localparam UART_STOP_BITS   = 1;
    localparam UART_PARITY_BITS = 1;

    wire [`UART_DATA_BITS-1:0] uart_tx_buffer;
    wire                       uart_tx_busy;
    wire                       uart_tx_burst_start;

    uart_tx #(
        .FPGA_CORE_CLK_HZ(CORE_CLK_HZ),
        .BAUD_RATE       (UART_BAUD_RATE),
        .STOP_BITS       (UART_STOP_BITS),
        .USE_PARITY_BIT  (UART_PARITY_BITS)
    ) uart_tx_inst(
        .i_sys_clk       (i_sys_clk),
        .i_sys_rst_n     (i_sys_rst_n),
        .i_data          (uart_tx_buffer),
        .i_tx_burst_start(uart_tx_burst_start),
        .o_tx            (o_uart_tx),
        .o_busy          (uart_tx_busy)
    );

    wire [`UART_DATA_BITS-1:0] uart_rx_buffer;
    wire                       uart_rx_data_valid;
    wire                       uart_rx_frame_error;
    wire                       uart_rx_busy;
   
    uart_rx #(
        .FPGA_CORE_CLK_HZ(CORE_CLK_HZ),
        .BAUD_RATE       (UART_BAUD_RATE),
        .STOP_BITS       (UART_STOP_BITS),
        .USE_PARITY_BIT  (UART_PARITY_BITS)
    ) uart_rx_inst(
        .i_sys_clk         (i_sys_clk),
        .i_sys_rst_n       (i_sys_rst_n),
        .i_rx              (i_uart_rx),
        .o_data            (uart_rx_buffer),
        .o_data_ready_pulse(uart_rx_data_valid),
        .o_frame_error     (uart_rx_frame_error),
        .o_busy            (uart_rx_busy)
    );

    wire [`UART_DATA_BITS-1:0] fifo_out;
    wire                       fifo_full;
    wire                       fifo_empty;
    wire                       fifo_wr_en;
    wire                       fifo_rd_en;

    assign fifo_wr_en = uart_rx_data_valid;
    assign fifo_rd_en = !fifo_empty && !uart_tx_busy;

    fifo_sync #(
        .DATA_WIDTH(`UART_DATA_BITS),
        .DEPTH     (16) 
    ) uart_txrx_sync_fifo (
        .i_sys_clk  (i_sys_clk),
        .i_sys_rst_n(i_sys_rst_n),
        .i_data     (uart_rx_buffer),
        .i_wr_en    (fifo_wr_en),
        .i_rd_en    (fifo_rd_en),
        .o_data     (fifo_out),
        .o_full     (fifo_full),
        .o_empty    (fifo_empty)
    );

    assign uart_tx_buffer      = fifo_out;
    assign uart_tx_burst_start = fifo_rd_en;

    assign o_uart_led_tx = uart_tx_busy;
    assign o_uart_led_rx = uart_rx_busy;
endmodule

`timescale 1ns / 1ps
`include "uart_common.vh"

module fifo_sync #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
)(
    input wire                   i_sys_clk,
    input wire                   i_sys_rst_n,
    input wire[DATA_WIDTH-1:0]   i_data,
    input wire                   i_wr_en,
    input wire                   i_rd_en,

    output wire[DATA_WIDTH-1:0]  o_data,
    output wire                  o_full,
    output wire                  o_empty
);
    localparam PTR_WIDTH = $clog2(DEPTH);

    reg [DATA_WIDTH-1:0]  memory[0:DEPTH-1];
    reg [PTR_WIDTH-1:0 ]  wr_ptr;
    reg [PTR_WIDTH-1:0 ]  rd_ptr;
    reg [PTR_WIDTH:0   ]  count;

    assign o_data  = memory[rd_ptr];
    assign o_full  = (count == DEPTH);
    assign o_empty = (count == 0);

    always @(posedge i_sys_clk or negedge i_sys_rst_n) begin
        if (!i_sys_rst_n) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count  <= 0;
        end else begin
            if (i_wr_en && !o_full) begin
                memory[wr_ptr] <= i_data;
                wr_ptr         <= (wr_ptr == DEPTH-1) ? 0 : wr_ptr + 1;
            end 

            if (i_rd_en && !o_empty) begin
                rd_ptr <= (rd_ptr == DEPTH-1) ? 0 : rd_ptr + 1;
            end

            count <= count
                + ((i_wr_en && !o_full ) ? 1'b1 : 1'b0)
                - ((i_rd_en && !o_empty) ? 1'b1 : 1'b0);
        end
    end
endmodule
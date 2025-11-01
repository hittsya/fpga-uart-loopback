`ifndef __UART_DEFS__
`define __UART_DEFS__

`define UART_DATA_BITS           8
`define UART_PARITY_MODE_NONE    2'b00
`define UART_PARITY_MODE_EVEN    2'b01
`define UART_PARITY_MODE_ODD     2'b10
`define UART_FSM_STATE_IDLE      2'b00
`define UART_FSM_STATE_START     2'b01
`define UART_FSM_STATE_WORKING   2'b10
`define UART_FSM_STATE_STOP      2'b11

`endif //__UART_DEFS__
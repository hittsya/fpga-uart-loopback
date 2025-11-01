set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports i_sys_clk]
set_property -dict {PACKAGE_PIN U19 IOSTANDARD LVCMOS33} [get_ports i_sys_rst_n]

set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports o_uart_tx]
set_property -dict {PACKAGE_PIN M20 IOSTANDARD LVCMOS33} [get_ports i_uart_rx]

set_property -dict {PACKAGE_PIN R19 IOSTANDARD LVCMOS33} [get_ports o_uart_led_tx]
set_property -dict {PACKAGE_PIN V13 IOSTANDARD LVCMOS33} [get_ports o_uart_led_rx]
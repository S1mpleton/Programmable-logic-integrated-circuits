# RTL build with direct 100 MHz clock on W5.
create_clock -period 10.000 -name sys_clk [get_ports {clk}]

# ============================================================
# Basys3 constraints for lab2 (Begayushchiy svetodiod)
# ============================================================

# ---------- Clock 100 MHz ----------
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

# ---------- Buttons ----------
set_property PACKAGE_PIN U18 [get_ports rst_btn]    ;# btnC
set_property PACKAGE_PIN V17 [get_ports start_btn]  ;# btnU
set_property PACKAGE_PIN W19 [get_ports dir_btn]    ;# btnL
set_property IOSTANDARD LVCMOS33 [get_ports {rst_btn start_btn dir_btn}]

# ---------- LEDs ----------
set_property PACKAGE_PIN L1 [get_ports {led[0]}]
set_property PACKAGE_PIN P1 [get_ports {led[1]}]
set_property PACKAGE_PIN N3 [get_ports {led[2]}]
set_property PACKAGE_PIN P3 [get_ports {led[3]}]
set_property PACKAGE_PIN W2 [get_ports {led[4]}]
set_property PACKAGE_PIN U1 [get_ports {led[5]}]
set_property PACKAGE_PIN T2 [get_ports {led[6]}]
set_property PACKAGE_PIN R2 [get_ports {led[7]}]
set_property PACKAGE_PIN W7 [get_ports {led[8]}]
set_property PACKAGE_PIN W6 [get_ports {led[9]}]
set_property PACKAGE_PIN U8 [get_ports {led[10]}]
set_property PACKAGE_PIN V8 [get_ports {led[11]}]
set_property PACKAGE_PIN U5 [get_ports {led[12]}]
set_property PACKAGE_PIN V5 [get_ports {led[13]}]
set_property PACKAGE_PIN U7 [get_ports {led[14]}]
set_property PACKAGE_PIN V7 [get_ports {led[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]

# ---------- 7-segment display ----------
set_property PACKAGE_PIN W4 [get_ports {seg[0]}]
set_property PACKAGE_PIN V4 [get_ports {seg[1]}]
set_property PACKAGE_PIN U4 [get_ports {seg[2]}]
set_property PACKAGE_PIN V1 [get_ports {seg[3]}]
set_property PACKAGE_PIN W1 [get_ports {seg[4]}]
set_property PACKAGE_PIN U2 [get_ports {seg[5]}]
set_property PACKAGE_PIN V2 [get_ports {seg[6]}]
set_property PACKAGE_PIN W3 [get_ports dp]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[*] dp}]

# ---------- Anodes (verify in I/O Ports if mismatch) ----------
set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[*]}]
# Base clock
create_clock -name clk -period 20.000 [get_ports clk]

# Derive PLL generated clocks
derive_pll_clocks

# Clock uncertainty
derive_clock_uncertainty

# Generated clocks present in the design: clk[0] (25 MHz), clk[2] (25 MHz
# shifted 180 deg), clk[4] (50 MHz shifted -1 ns for the SDRAM clock output).
# clk[1] and clk[3] are unused/not generated in this build.
set_clock_groups -asynchronous \
   -group {u_pll|altpll_component|auto_generated|pll1|clk[0]} \
   -group {u_pll|altpll_component|auto_generated|pll1|clk[2]} \
   -group {u_pll|altpll_component|auto_generated|pll1|clk[4]}

# Asynchronous reset and slow serial input
set_false_path -from [get_ports resetn]
set_false_path -from [get_ports uart_rx]

# SD card MISO is sampled by the shifted 25 MHz SD clock
set clk_25m [get_clocks {u_pll|altpll_component|auto_generated|pll1|clk[0]}]
set clk_sd  [get_clocks {u_pll|altpll_component|auto_generated|pll1|clk[2]}]
set_input_delay -clock $clk_sd -max 5.0 [get_ports sd_miso]
set_input_delay -clock $clk_sd -min 1.0 [get_ports sd_miso]

# VGA, UART and SD outputs launched from the 25 MHz clock
set slow_out_ports [get_ports {vga_rgb* vga_hsync vga_vsync uart_tx sd_mosi sd_cs_n}]
set_output_delay -clock $clk_25m -max 5.0 $slow_out_ports
set_output_delay -clock $clk_25m -min 0.0 $slow_out_ports

# Clock output pins
set_false_path -to [get_ports {sd_clk_dev sdram0_clk sdram1_clk}]

# SDRAM controller runs on sys_clk = clk (50 MHz).  Placeholder board budget;
# replace with data-sheet + board flight-time values for sign-off.
set sdram_out_ports [get_ports {
   sdram0_addr* sdram0_ba* sdram0_cas_n sdram0_ras_n sdram0_we_n
   sdram0_cs_n sdram0_cke sdram0_dqm* sdram0_dq*
   sdram1_addr* sdram1_ba* sdram1_cas_n sdram1_ras_n sdram1_we_n
   sdram1_cs_n sdram1_cke sdram1_dqm* sdram1_dq*
}]
set_output_delay -clock [get_clocks clk] -max 5.0 $sdram_out_ports
set_output_delay -clock [get_clocks clk] -min 0.0 $sdram_out_ports
set sdram_dq_in_ports [get_ports {sdram0_dq[0] sdram0_dq[1] sdram0_dq[2] sdram0_dq[3] sdram0_dq[4] sdram0_dq[5] sdram0_dq[6] sdram0_dq[7] sdram0_dq[8] sdram0_dq[9] sdram0_dq[10] sdram0_dq[11] sdram0_dq[12] sdram0_dq[13] sdram0_dq[14] sdram0_dq[15] sdram1_dq[0] sdram1_dq[1] sdram1_dq[2] sdram1_dq[3] sdram1_dq[4] sdram1_dq[5] sdram1_dq[6] sdram1_dq[7] sdram1_dq[8] sdram1_dq[9] sdram1_dq[10] sdram1_dq[11] sdram1_dq[12] sdram1_dq[13] sdram1_dq[14] sdram1_dq[15]}]
set_input_delay -clock [get_clocks clk] -max 5.0 $sdram_dq_in_ports
set_input_delay -clock [get_clocks clk] -min 3.0 $sdram_dq_in_ports

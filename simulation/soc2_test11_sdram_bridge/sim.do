radix -symbolic

add wave -position end sim:/top_tb/clk
add wave -position end sim:/top_tb/reset_n
add wave -position end sim:/top_tb/s_awvalid
add wave -position end sim:/top_tb/s_awready
add wave -position end sim:/top_tb/s_wvalid
add wave -position end sim:/top_tb/s_wready
add wave -position end sim:/top_tb/s_bvalid
add wave -position end sim:/top_tb/s_bready
add wave -position end sim:/top_tb/s_arvalid
add wave -position end sim:/top_tb/s_arready
add wave -position end sim:/top_tb/s_rvalid
add wave -position end sim:/top_tb/s_rlast
add wave -position end sim:/top_tb/s_rready
add wave -position end sim:/top_tb/s_rdata
add wave -position end sim:/top_tb/m_read
add wave -position end sim:/top_tb/m_write
add wave -position end sim:/top_tb/m_readdatavalid
add wave -position end sim:/top_tb/dut/state

run -all
quit -f

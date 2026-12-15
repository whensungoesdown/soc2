#!/bin/bash
#
# soc2_test11_sdram_bridge: AXI handshake regression test for the SDRAM
# bridge (axi_burst_master_to_avalon16).
#
# Uses the ModelSim flow of the other SoC2 tests.  The test is a single
# module, so it does not need the full SoC file list.
#
set -e

cd "$(dirname "$0")"

./clean.sh

vlib work
vlog ../../rtl/sdram/rtl/sdram_bridge.v ../../tb/soc2_test11_sdram_bridge_top_tb.v
vsim -c -do sim.do top_tb | tee run.log

grep -q "PASS" run.log

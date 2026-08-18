##	+----------------------------------------------------------------
##	|		 Synthesis and Optimization of Digital Systems			|
##	|				Politecnico di Torino - TO - Italy				|
##	|						DAUIN - EDA GROUP						|
##	+----------------------------------------------------------------
##	|	author: Valentino Peluso									|
##	|	mail:	valentino.peluso@polito.it							|
##	|	title:	pt_analysis.tcl										|
##	+----------------------------------------------------------------
##	| 	Copyright 2026 DAUIN - EDA GROUP							|
##	+----------------------------------------------------------------

######################################################################
##
## SPECIFY LIBRARIES
##
######################################################################

# SOURCE SETUP FILE
source "./tech/STcmos65/synopsys_pt.setup"

# DEFINE OPTIONS
set report_default_significant_digits 6
set power_enable_analysis true

# SUPPRESS WARNING MESSAGES
suppress_message RC-004
suppress_message PTE-003
suppress_message UID-401
suppress_message ENV-003
suppress_message UITE-489
suppress_message CMD-041
suppress_message PLIB-166
suppress_message PLIB-167
suppress_message PTE-139
suppress_message NED-045
######################################################################
##
## READ DESIGN
##
######################################################################
# DEFINE CIRCUITS
set blockName siphash_core

# DEFINE INPUT FILES
set dir "./saved/${blockName}/synthesis"
set in_verilog_filename "${dir}/${blockName}_postsyn.v"
set in_sdc_filename "${dir}/${blockName}_postsyn.sdc"

# READ
read_verilog $in_verilog_filename
link_design $blockName
read_sdc $in_sdc_filename

set_ideal_network clk
set_ideal_network areset

update_timing -full

set_user_attribute [find library CORE65LPLVT] default_threshold_voltage_group LVT
set_user_attribute [find library CORE65LPSVT] default_threshold_voltage_group SVT
set_user_attribute [find library CORE65LPHVT] default_threshold_voltage_group HVT

read_vcd "./saved/siphash_core/simulation/siphash_core.vcd" -strip_path "tb_siphash_core/dut"
update_power

echo "========================================"
echo "      MULTI-VT CELL PERCENTAGES         "
echo "========================================"
report_threshold_voltage_group

# 4. Report Area (Using the assignment's suggested filter)
echo "========================================"
echo "              AREA (um2)                "
echo "========================================"
set total_area 0.0
set gates [get_cells -hierarchical -filter "is_hierarchical == false"]
foreach_in_collection cell $gates {
    set cell_area [get_attribute $cell area]
    set total_area [expr $total_area + $cell_area]
}
echo "Total Area: $total_area um2"

# 5. Report Slack
echo "========================================"
echo "             SLACK (ns)                 "
echo "========================================"
report_timing

# 6. Report Power
echo "========================================"
echo "  POWER (LEAKAGE & DYNAMIC in mW)       "
echo "========================================"
report_power

exit
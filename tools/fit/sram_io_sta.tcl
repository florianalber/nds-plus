# Post-fit STA of the async SRAM's pins (rtl/pocket/nds_sram.sv) on an
# existing full-chip DS fit, without refitting:
#   cd <fit dir>; quartus_sta -t <repo>/tools/fit/sram_io_sta.tcl
# ds.sdc cuts these paths (the protocol fixes them, not the placement), so this
# reads ds.sdc without those two false paths and times the pins against
# clk_sys with zero external delay. Per corner, with T = clk_sys' period:
#   out = T - (setup slack to the pin)      clock edge at the pin register -> pad
#   in  = T - (setup slack from the pin)    pad -> dq's input register, with its setup
# (the clock's own delay is in both with opposite signs). A read sampled RA
# clocks after its address leaves the chip RA * T - out - in for tAA.
# Writes sram_io.txt (summary) and sram_io_paths.txt (worst paths).
project_open apf_top
create_timing_netlist
set f [open ds.sdc]; set t [read $f]; close $f
set o [open sram_io_tmp.sdc w]
foreach line [split $t "\n"] { if {![regexp {^set_false_path.*sram_} $line]} { puts $o $line } }
close $o
read_sdc sram_io_tmp.sdc
set sys ""
foreach_in_collection c [all_clocks] {
  set n [get_clock_info -name $c]
  if {[string match {*general\[5\]*} $n]} { set sys $n }
}
if {$sys eq ""} { error "no clk_sys clock (core PLL output 5)" }
set T [get_clock_info -period [get_clocks $sys]]
set p_ctl [get_ports {sram_a[*] sram_oe_n sram_ub_n sram_lb_n}]
set p_we  [get_ports {sram_we_n}]
set p_dq  [get_ports {sram_dq[*]}]
set_output_delay -clock $sys 0 $p_ctl
set_output_delay -clock $sys 0 $p_we
set_output_delay -clock $sys 0 $p_dq
set_input_delay  -clock $sys 0 $p_dq
set out [open sram_io.txt w]
puts $out [format "clk_sys %s period %.3f ns" $sys $T]
foreach cond [get_available_operating_conditions] {
  set_operating_conditions $cond
  update_timing_netlist
  set s_ctl [lindex [report_timing -setup -to $p_ctl -npaths 4 -detail full_path -file sram_io_paths.txt -append -panel_name "address and lanes out, max $cond"] 1]
  set s_we  [lindex [report_timing -setup -to $p_we  -npaths 1 -detail full_path -file sram_io_paths.txt -append -panel_name "we out, max $cond"] 1]
  set s_dqo [lindex [report_timing -setup -to $p_dq  -npaths 4 -detail full_path -file sram_io_paths.txt -append -panel_name "dq out, max $cond"] 1]
  set s_in  [lindex [report_timing -setup -from $p_dq -npaths 4 -detail full_path -file sram_io_paths.txt -append -panel_name "dq in, max $cond"] 1]
  set h_ctl [lindex [report_timing -hold -to $p_ctl -npaths 4 -detail summary -file sram_io_paths.txt -append -panel_name "address and lanes out, min $cond"] 1]
  set h_we  [lindex [report_timing -hold -to $p_we  -npaths 1 -detail summary -file sram_io_paths.txt -append -panel_name "we out, min $cond"] 1]
  set h_in  [lindex [report_timing -hold -from $p_dq -npaths 4 -detail summary -file sram_io_paths.txt -append -panel_name "dq in, min $cond"] 1]
  set o_ctl [expr {$T - $s_ctl}]; set o_we [expr {$T - $s_we}]; set o_dq [expr {$T - $s_dqo}]; set i_dq [expr {$T - $s_in}]
  puts $out [format "%-22s out max: a/oe/ub/lb %.3f  we %.3f  dq %.3f | out min: a/oe/ub/lb %.3f  we %.3f | in (pad to register, setup) %.3f, hold slack %.3f" \
      $cond $o_ctl $o_we $o_dq $h_ctl $h_we $i_dq $h_in]
  foreach ra {3 4 5} {
    puts $out [format "%-22s   RA %d: the chip has %.3f ns for tAA (55 ns)" $cond $ra [expr {$ra * $T - $o_ctl - $i_dq}]]
  }
  foreach wp {3 4} {
    puts $out [format "%-22s   WP %d: WE# low %.3f ns nominal, %.3f ns with the pin's max fall / min rise (tWP 45 ns)" $cond $wp [expr {$wp * $T}] [expr {$wp * $T - $o_we + $h_we}]]
  }
}
close $out
delete_timing_netlist
project_close

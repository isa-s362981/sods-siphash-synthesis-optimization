proc custom_report {delay_type} {
    # Validate the input argument
    if {$delay_type != "min" && $delay_type != "max"} {
        puts "Error: delay_type must be min or max"
        return
    }

    set paths [get_timing_paths -delay_type $delay_type -max_paths 100000]

    set report_data [list]

    foreach_in_collection path $paths {
        
        set endpoint_pt [get_attribute $path endpoint]
        set endpoint_obj [get_attribute $endpoint_pt object]
        set ep_name [get_attribute $endpoint_obj full_name]

        set slack [get_attribute $path slack]
        set area_LVT 0.0
        set area_SVT 0.0
        set area_HVT 0.0
        catch {unset visited_cells}
        array set visited_cells {}
        foreach_in_collection timing_point [get_attribute $path points] {
            
            set point_object [get_attribute $timing_point object]
            
            set cell [get_cells -of_objects $point_object -quiet]

            if {[sizeof_collection $cell] > 0} {
                set cell_name [get_attribute $cell full_name]
                
                if {![info exists visited_cells($cell_name)]} {
                    set visited_cells($cell_name) 1
                    
                    set cell_area [get_attribute $cell area]
                    set ref_name [get_attribute $cell ref_name]

                    if {[string match "*_LL_*" $ref_name]} {
                        set area_LVT [expr {$area_LVT + $cell_area}]
                    } elseif {[string match "*_LS_*" $ref_name]} {
                        set area_SVT [expr {$area_SVT + $cell_area}]
                    } elseif {[string match "*_LH_*" $ref_name]} {
                        set area_HVT [expr {$area_HVT + $cell_area}]
                    }
                }
            }
        }

        lappend report_data [list $ep_name $slack $area_LVT $area_SVT $area_HVT]
    }

    set sorted_data [lsort -real -decreasing -index 2 $report_data]

    foreach row $sorted_data {
        set ep_val  [lindex $row 0]
        set sl_val  [lindex $row 1]
        set lvt_val [lindex $row 2]
        set svt_val [lindex $row 3]
        set hvt_val [lindex $row 4]
        
        puts "$ep_val $sl_val $lvt_val $svt_val $hvt_val"
    }
}
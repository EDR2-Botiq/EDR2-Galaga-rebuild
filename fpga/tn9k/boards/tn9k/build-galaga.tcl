if {[catch {
    set board_dir [file dirname [file normalize [info script]]]
    set repo_dir  [file normalize [file join $board_dir .. ..]]
    set rtl_dir   [file join $repo_dir rtl]
    set hdmi_dir  [file join $rtl_dir third_party hdmi]

    create_project -name galaga_tn9k -dir [pwd] -pn GW1NR-LV9QN88PC6/I5 -device_version C

    # Keep Z80 instruction behaviour identical to the simulation manifest.
    set defines {}
    set manifest [open [file join $rtl_dir galaga_core.f] r]
    while {[gets $manifest source] >= 0} {
        set source [string trim $source]
        if {$source eq ""} { continue }
        if {[regexp {^\+define\+([A-Za-z0-9_]+)$} $source -> macro]} {
            lappend defines "${macro}=1"
            continue
        }
        add_file [file join $repo_dir $source]
    }
    close $manifest
    set_option -verilog_define $defines

    # HDMI encoder
    foreach source [glob -directory $hdmi_dir *.sv] {
        add_file $source
    }

    # Tang Nano 9K board wrapper, constraints
    foreach source {
        tn9k_hdmi_output.sv
        rotated_viewport.sv
        crt_filter.sv
        direct_dip_reader.sv
        galaga_tn9k_top.sv
        galaga.cst
        galaga.sdc
    } {
        add_file [file join $board_dir $source]
    }

    set_option -top_module galaga_tn9k_top -output_base_name galaga_tn9k -verilog_std sysv2017
    set_option -include_path [list [pwd]]
    set_option -bit_security 0
    set_option -bit_compress 1
    # Pins 54-56 are dual-purpose SSPI config pins; the board boots from
    # embedded flash, so release SSPI for general I/O
    set_option -use_sspi_as_gpio 1
    run all
} err]} {
    puts stderr $err
    exit 1
}
exit

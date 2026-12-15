if {[catch {
    set board_dir [file dirname [file normalize [info script]]]
    set repo_dir  [file normalize [file join $board_dir .. ..]]
    set rtl_dir   [file join $repo_dir rtl]
    set tv80_dir  [file join $rtl_dir third_party tv80]
    set hdmi_dir  [file join $rtl_dir third_party hdmi]

    create_project -name galaga_tn9k -dir [pwd] -pn GW1NR-LV9QN88PC6/I5 -device_version C

    # TV80 Z80 CPU cores
    foreach source {tv80s.v tv80_core.v tv80_alu.v tv80_mcode.v tv80_reg.v} {
        add_file [file join $tv80_dir $source]
    }

    # Galaga RTL core (with 4-line ring buffer instead of full framebuffer)
    foreach source {
        galaga_cpu_board.sv
        mb8844.sv
        galaga_54xx.sv
        galaga_io_06xx.sv
        galaga_sound.sv
        galaga_video.sv
        galaga_palette.sv
        galaga_linebuffer.sv
        galaga_core.sv
    } {
        add_file [file join $rtl_dir $source]
    }

    # HDMI encoder
    foreach source [glob -directory $hdmi_dir *.sv] {
        add_file $source
    }

    # Tang Nano 9K board wrapper, constraints
    foreach source {
        tn9k_hdmi_output.sv
        rotated_viewport.sv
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
    # DIP bank pins 54/55/56 are dual-purpose SSPI config pins; the board boots
    # from embedded flash, so release SSPI for general I/O
    set_option -use_sspi_as_gpio 1
    run all
} err]} {
    puts stderr $err
    exit 1
}
exit

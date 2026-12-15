// Tang Nano 9K Timing Constraints (27 MHz input, 135 MHz HDMI serial, 27 MHz pixel, 6.75 MHz max video, 3.375 MHz max CPU)
create_clock -name clk_27m    -period 37.037  [get_ports {clk}]
create_clock -name serial_clk -period 7.407   [get_nets {hdmi_output/serial_clk}]
create_clock -name pixel_clk  -period 37.037  [get_nets {pixel_clk}]
create_clock -name video_clk  -period 148.148 [get_nets {galaga_video_clk}]
create_clock -name cpu_clk    -period 296.296 -waveform {74.074 222.222} [get_nets {galaga_cpu_clk}]

set_clock_groups -asynchronous -group [get_clocks {clk_27m}] -group [get_clocks {serial_clk pixel_clk}] -group [get_clocks {video_clk cpu_clk}]

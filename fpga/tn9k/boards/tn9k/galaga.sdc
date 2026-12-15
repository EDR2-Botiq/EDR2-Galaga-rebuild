// Tang Nano 9K clocks. The NCO's shortest video and CPU periods are 12 and 24 pixel clocks.
create_clock -name clk_27m    -period 37.037  [get_ports {clk}]
create_clock -name serial_clk -period 2.693   [get_nets {hdmi_output/serial_clk}]
create_clock -name pixel_clk  -period 13.468  [get_nets {pixel_clk}]
create_clock -name video_clk  -period 161.616 [get_nets {galaga_video_clk}]
create_clock -name cpu_clk    -period 323.232 -waveform {80.808 242.424} [get_nets {galaga_cpu_clk}]

set_clock_groups -asynchronous -group [get_clocks {clk_27m}] -group [get_clocks {serial_clk pixel_clk}] -group [get_clocks {video_clk cpu_clk}]

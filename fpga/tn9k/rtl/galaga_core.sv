// Complete Galaga arcade hardware core:
//   - Triple-Z80 CPU board (galaga_cpu_board)
//   - Namco 06xx / 51xx / 54xx custom I/O & SFX (galaga_io_06xx)
//   - Namco 3-channel WSG + SFX mixer (galaga_sound)
//   - Tilemap + 64-sprite + starfield renderer (galaga_video)
module galaga_core #(
    parameter MAIN_ROM       = "",
    parameter MOTION_ROM     = "",
    parameter SOUND_ROM      = "",
    parameter TILE_GFX_ROM   = "",
    parameter SPRITE_GFX_ROM = "",
    parameter TILE_CLUT_PROM = "",
    parameter SPR_CLUT_PROM  = "",
    parameter SOUND_PROM     = "",
    parameter NAMCO54_ROM    = ""
) (
    input  wire               cpu_clk,     // 3.072 MHz
    input  wire               video_clk,   // 6.144 MHz
    input  wire               reset_n,

    // Cabinet DIP switches (active-high bit = switch OFF, matches MAME defaults)
    input  wire [7:0]         dip_a,
    input  wire [7:0]         dip_b,

    // Active-high player and cabinet controls
    input  wire               coin1,
    input  wire               coin2,
    input  wire               start1,
    input  wire               start2,
    input  wire               p1_left,
    input  wire               p1_right,
    input  wire               p1_fire,
    input  wire               p2_left,
    input  wire               p2_right,
    input  wire               p2_fire,
    input  wire               test_sw,

    // Native 288x224 video stream (video_clk domain)
    output wire               pixel_valid,
    output wire [8:0]         pixel_x,
    output wire [7:0]         pixel_y,
    output wire [6:0]         pixel_code,

    // Mixed 16-bit signed PCM audio (cpu_clk domain, updated at 96 kHz)
    output wire signed [15:0] audio_pcm,

    // Live telemetry for status displays
    output wire               stat_vblank,
    output wire               stat_star_en,
    output wire [7:0]         stat_credits_bcd
);
    wire        io_nmi_n;
    wire [7:0]  io_read_data;
    wire        io_control;
    wire        io_read;
    wire        io_write;
    wire [7:0]  io_write_data;

    wire        sound_write;
    wire [4:0]  sound_addr;
    wire [3:0]  sound_data;
    wire [7:0]  video_latch;
    wire        peripherals_reset_n;

    wire [12:0] video_ram_addr;
    wire [7:0]  video_ram_data;
    wire [7:0]  raster_pair;
    wire [8:0]  raster_line;

    wire signed [11:0] sfx_audio;

    galaga_cpu_board #(
        .MAIN_ROM(MAIN_ROM),
        .MOTION_ROM(MOTION_ROM),
        .SOUND_ROM(SOUND_ROM)
    ) cpu_board (
        .cpu_clk(cpu_clk),
        .reset_n(reset_n),
        .dip_a(dip_a),
        .dip_b(dip_b),
        .io_nmi_n(io_nmi_n),
        .io_read_data(io_read_data),
        .io_control(io_control),
        .io_read(io_read),
        .io_write(io_write),
        .io_write_data(io_write_data),
        .sound_write(sound_write),
        .sound_addr(sound_addr),
        .sound_data(sound_data),
        .video_latch(video_latch),
        .peripherals_reset_n(peripherals_reset_n),
        .video_clk(video_clk),
        .video_ram_addr(video_ram_addr),
        .video_ram_data(video_ram_data),
        .raster_pair(raster_pair),
        .raster_line(raster_line)
    );

    galaga_io_06xx #(
        .NAMCO54_ROM(NAMCO54_ROM)
    ) io_06xx (
        .cpu_clk(cpu_clk),
        .reset_n(peripherals_reset_n),
        .io_control(io_control),
        .io_read(io_read),
        .io_write(io_write),
        .io_write_data(io_write_data),
        .io_read_data(io_read_data),
        .io_nmi_n(io_nmi_n),
        .dip_free_play(dip_b[2:0] == 3'd0),
        .coin1(coin1),
        .coin2(coin2),
        .start1(start1),
        .start2(start2),
        .p1_left(p1_left),
        .p1_right(p1_right),
        .p1_fire(p1_fire),
        .p2_left(p2_left),
        .p2_right(p2_right),
        .p2_fire(p2_fire),
        .test_sw(test_sw),
        .sfx_audio(sfx_audio),
        .credits_bcd(stat_credits_bcd)
    );

    assign stat_vblank  = (raster_line >= 9'd224);
    assign stat_star_en = video_latch[5];

    galaga_sound #(
        .SOUND_PROM(SOUND_PROM)
    ) sound (
        .cpu_clk(cpu_clk),
        .reset_n(peripherals_reset_n),
        .sound_write(sound_write),
        .sound_addr(sound_addr),
        .sound_data(sound_data),
        .sfx_audio(sfx_audio),
        .audio_pcm(audio_pcm)
    );

    galaga_video #(
        .TILE_GFX_ROM(TILE_GFX_ROM),
        .SPRITE_GFX_ROM(SPRITE_GFX_ROM),
        .TILE_CLUT_PROM(TILE_CLUT_PROM),
        .SPR_CLUT_PROM(SPR_CLUT_PROM)
    ) video (
        .video_clk(video_clk),
        .reset_n(reset_n),
        .raster_pair(raster_pair),
        .raster_line(raster_line),
        .video_latch(video_latch),
        .video_ram_addr(video_ram_addr),
        .video_ram_data(video_ram_data),
        .pixel_valid(pixel_valid),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .pixel_code(pixel_code)
    );
endmodule

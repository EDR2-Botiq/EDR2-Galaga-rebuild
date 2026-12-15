// Galaga video renderer: 36x28 tilemap, 64-sprite line buffer, and scrolling starfield.
// Outputs 7-bit pixel codes at video_clk (6.144 MHz):
//   bit 6 == 0: palette index pixel_code[4:0] (0..15 sprites, 16..31 tiles)
//   bit 6 == 1: starfield/background 6-bit RGB222 {B[1:0], G[1:0], R[1:0]} (0 = black)
module galaga_video #(
    parameter TILE_GFX_ROM   = "",
    parameter SPRITE_GFX_ROM = "",
    parameter TILE_CLUT_PROM = "",
    parameter SPR_CLUT_PROM  = ""
) (
    input  wire        video_clk,
    input  wire        reset_n,

    // Raster timing and video control from galaga_cpu_board
    input  wire [7:0]  raster_pair,
    input  wire [8:0]  raster_line,
    input  wire [7:0]  video_latch,

    // Shared RAM video read port (1-cycle registered read on posedge video_clk)
    output reg  [12:0] video_ram_addr,
    input  wire [7:0]  video_ram_data,

    // Pixel output for framebuffer (288x224 active area)
    output reg         pixel_valid,
    output reg  [8:0]  pixel_x,
    output reg  [7:0]  pixel_y,
    output reg  [6:0]  pixel_code
);
    // Graphics ROMs and Color Lookup PROMs
    reg [7:0] tile_gfx    [0:4095];
    reg [7:0] sprite_gfx  [0:8191];
    reg [7:0] tile_clut   [0:255];
    reg [7:0] sprite_clut [0:255];

    initial begin
        if (TILE_GFX_ROM   != "") $readmemh(TILE_GFX_ROM,   tile_gfx);
        if (SPRITE_GFX_ROM != "") $readmemh(SPRITE_GFX_ROM, sprite_gfx);
        if (TILE_CLUT_PROM != "") $readmemh(TILE_CLUT_PROM, tile_clut);
        if (SPR_CLUT_PROM  != "") $readmemh(SPR_CLUT_PROM,  sprite_clut);
    end

    wire flip_screen = video_latch[7];
    wire star_enable = video_latch[5];

    // Derive 0..383 pixel counter synced to raster_pair (0..191)
    reg [7:0] raster_pair_d;
    reg [8:0] h_cnt;
    always @(posedge video_clk or negedge reset_n) begin
        if (!reset_n) begin
            raster_pair_d <= 8'd0;
            h_cnt         <= 9'd0;
        end else begin
            raster_pair_d <= raster_pair;
            if (raster_pair == 8'd0 && raster_pair_d != 8'd0)
                h_cnt <= 9'd0;
            else if (h_cnt == 9'd383)
                h_cnt <= 9'd0;
            else
                h_cnt <= h_cnt + 9'd1;
        end
    end

    wire active_line = (raster_line < 9'd224);
    wire [7:0] cur_y  = raster_line[7:0];
    wire [7:0] next_y = (raster_line == 9'd263) ? 8'd0 : (raster_line[7:0] + 8'd1);
    wire       next_line_visible = (raster_line == 9'd263) || (raster_line < 9'd223);

    // -------------------------------------------------------------------------
    // Tilemap fetch pipeline
    // We prefetch the next 8-pixel tile at h_cnt[2:0] == 0 (code) and 1 (color),
    // or at h_cnt = 376..383 for tile 0.
    // Let's prefetch tile (tile_col) when h_cnt is 8 pixels ahead:
    //   h_cnt = 376..383 -> prefetch col 0
    //   h_cnt = 0..7     -> display col 0, prefetch col 1
    //   ...
    //   h_cnt = 272..279 -> display col 34, prefetch col 35
    //   h_cnt = 280..287 -> display col 35
    // -------------------------------------------------------------------------
    wire       prefetch_next_line = (h_cnt >= 9'd376);
    wire [8:0] prefetch_x = prefetch_next_line ? (h_cnt - 9'd376) : (h_cnt + 9'd8);
    wire       tile_prefetch_en = (prefetch_next_line && next_line_visible) ||
                                  (active_line && (h_cnt < 9'd280));
    wire       tile_req_code    = tile_prefetch_en && (h_cnt[2:0] == 3'd0);
    wire       tile_req_color   = tile_prefetch_en && (h_cnt[2:0] == 3'd1);
    wire       tile_ram_busy    = tile_req_code || tile_req_color;

    wire [5:0] raw_col = prefetch_x[8:3];
    wire [4:0] raw_row = prefetch_next_line ? next_y[7:3] : cur_y[7:3];
    wire [5:0] eff_col = flip_screen ? (6'd35 - raw_col) : raw_col;
    wire [4:0] eff_row = flip_screen ? (5'd27 - raw_row) : raw_row;

    // MAME galaga_state::tilemap_scan
    wire [4:0] map_row = eff_row + 5'd2;
    wire [5:0] map_col = eff_col - 6'd2;
    wire [9:0] tile_ram_idx = map_col[5] ? {map_col[4:0], map_row} : {map_row, map_col[4:0]};

    reg [6:0]  next_tile_code;
    reg [5:0]  next_tile_color;
    reg [6:0]  cur_tile_code;
    reg [5:0]  cur_tile_color;
    reg        tile_req_code_d;
    reg        tile_req_color_d;

    // -------------------------------------------------------------------------
    // Sprite evaluation & rendering into ping-pong line buffer (1 shared SDPB)
    // 1024x12 entry = {1'b1, line_y[7:1], clut[3:0]}; zeroed during VBlank.
    // Even lines (bank 0) and odd lines (bank 1) carry distinct y[7:1] tags
    // within a frame, eliminating per-line clears and Read-Before-Write.
    // -------------------------------------------------------------------------
    (* syn_ramstyle = "block_ram" *) reg [11:0] spr_buf [0:1023];
    integer i;
    initial begin
        for (i = 0; i < 1024; i = i + 1)
            spr_buf[i] = 12'd0;
    end

    // Sprite FSM states
    localparam [3:0]
        SP_IDLE      = 4'd0,
        SP_REQ_SY    = 4'd1,
        SP_REQ_FLAGS = 4'd2,
        SP_CHK_VIS   = 4'd3,
        SP_REQ_CODE  = 4'd4,
        SP_REQ_COLOR = 4'd5,
        SP_REQ_SXLO  = 4'd6,
        SP_REQ_SXHI  = 4'd7,
        SP_WAIT_SXHI = 4'd8,
        SP_DRAW      = 4'd9,
        SP_DONE      = 4'd10;

    reg [3:0]  sp_state;
    reg [5:0]  sp_idx;
    reg [7:0]  sp_sy_raw;
    reg [7:0]  sp_flags;
    reg [6:0]  sp_code;
    reg [5:0]  sp_color;
    reg [7:0]  sp_sx_lo;
    reg [1:0]  sp_sx_hi;
    reg [4:0]  sp_dy;
    reg [5:0]  sp_sub_x;
    reg        sp_ram_valid;
    reg [3:0]  sp_ram_dest;

    // Sprite coordinate decode (2-cycle early SY reject in SP_REQ_FLAGS,
    // exact sizey check in SP_CHK_VIS, and cocktail flip_screen Y inversion).
    wire       sp_flipx     = sp_flags[0] ^ flip_screen;
    wire       sp_flipy     = sp_flags[1] ^ flip_screen;
    wire       sp_sizex     = sp_flags[2];
    wire       sp_sizey     = sp_flags[3];
    wire       sp_chk_sizey = video_ram_data[3];
    wire [7:0] eval_y       = flip_screen ? (8'd223 - next_y) : next_y;

    wire [8:0]        sp_sy_pre0    = 9'd257 - {1'b0, video_ram_data};
    wire [8:0]        sp_sy_pre1    = 9'd241 - {1'b0, video_ram_data};
    wire signed [9:0] sp_dy_pre0    = $signed({2'b00, eval_y}) - ($signed({2'b00, sp_sy_pre0[7:0]}) - 10'sd32);
    wire signed [9:0] sp_dy_pre1    = $signed({2'b00, eval_y}) - ($signed({2'b00, sp_sy_pre1[7:0]}) - 10'sd32);
    wire              sp_sy_could_vis = ((sp_dy_pre0 >= 10'sd0) && (sp_dy_pre0 < 10'sd16)) ||
                                        ((sp_dy_pre1 >= 10'sd0) && (sp_dy_pre1 < 10'sd32));

    wire [8:0] sp_sy_calc   = 9'd257 - {1'b0, sp_sy_raw} - (sp_chk_sizey ? 9'd16 : 9'd0);
    wire signed [9:0]  sp_sy_pos = $signed({2'b00, sp_sy_calc[7:0]}) - 10'sd32;
    wire signed [9:0]  sp_dy_s   = $signed({2'b00, eval_y}) - sp_sy_pos;
    wire               sp_vis    = (sp_dy_s >= 10'sd0) && (sp_dy_s < (sp_chk_sizey ? 10'sd32 : 10'sd16));
    wire signed [10:0] sp_sx_pos = $signed({1'b0, sp_sx_hi, sp_sx_lo}) - 11'sd40;

    // Sprite GFX ROM address for current draw pixel
    wire       sp_tile_x   = sp_sub_x[4] ^ (sp_sizex & sp_flipx);
    wire       sp_tile_y   = sp_dy[4]    ^ (sp_sizey & sp_flipy);
    wire [6:0] sp_code_eff = sp_code + {5'd0, sp_tile_y, sp_tile_x};
    wire [3:0] sp_px_in    = sp_flipx ? (4'd15 - sp_sub_x[3:0]) : sp_sub_x[3:0];
    wire [3:0] sp_py_in    = sp_flipy ? (4'd15 - sp_dy[3:0])    : sp_dy[3:0];
    wire [12:0] sp_gfx_addr = {sp_code_eff, sp_py_in[3], sp_px_in[3:2], sp_py_in[2:0]};
    wire [1:0]  sp_bit_idx  = 2'd3 - sp_px_in[1:0];

    // Pipelined sprite GFX read
    reg [7:0]   sp_gfx_byte;
    reg         sp_draw_d1;
    reg [1:0]   sp_bit_idx_d1;
    reg [5:0]   sp_color_d1;
    reg signed [10:0] sp_draw_x_d1;

    wire [1:0] sp_px_val = {sp_gfx_byte[3'd4 + {1'b0, sp_bit_idx_d1}], sp_gfx_byte[{1'b0, sp_bit_idx_d1}]};
    wire [3:0] sp_clut_val = sprite_clut[{sp_color_d1, sp_px_val}][3:0];
    wire       sp_write_en = sp_draw_d1 && (h_cnt != 9'd0) && (sp_clut_val != 4'hF) &&
                             (sp_draw_x_d1 >= 11'sd0) && (sp_draw_x_d1 < 11'sd288);
    wire [8:0] sp_write_x  = flip_screen ? (9'd287 - sp_draw_x_d1[8:0]) : sp_draw_x_d1[8:0];

    // Shared RAM address mux (Tilemap has priority on h_cnt[2:0] == 0,1)
    reg [12:0] sp_ram_addr;
    reg        sp_ram_req;
    always @* begin
        if (tile_req_code)
            video_ram_addr = {3'b000, tile_ram_idx};
        else if (tile_req_color)
            video_ram_addr = {3'b001, tile_ram_idx};
        else
            video_ram_addr = sp_ram_addr;
    end

    // Sprite address generator based on state
    always @* begin
        sp_ram_req  = 1'b0;
        sp_ram_addr = 13'h0000;
        case (sp_state)
            SP_REQ_SY:    begin sp_ram_req = 1'b1; sp_ram_addr = {6'b011111, sp_idx, 1'b0}; end // 0x0F80 + 2*i
            SP_REQ_FLAGS: begin sp_ram_req = 1'b1; sp_ram_addr = {6'b100111, sp_idx, 1'b0}; end // 0x1380 + 2*i
            SP_REQ_CODE:  begin sp_ram_req = 1'b1; sp_ram_addr = {6'b010111, sp_idx, 1'b0}; end // 0x0B80 + 2*i
            SP_REQ_COLOR: begin sp_ram_req = 1'b1; sp_ram_addr = {6'b010111, sp_idx, 1'b1}; end // 0x0B81 + 2*i
            SP_REQ_SXLO:  begin sp_ram_req = 1'b1; sp_ram_addr = {6'b011111, sp_idx, 1'b1}; end // 0x0F81 + 2*i
            SP_REQ_SXHI:  begin sp_ram_req = 1'b1; sp_ram_addr = {6'b100111, sp_idx, 1'b1}; end // 0x1381 + 2*i
            default:      begin sp_ram_req = 1'b0; sp_ram_addr = 13'h0000; end
        endcase
    end

    // -------------------------------------------------------------------------
    // Scrolling Starfield (Namco 05xx 16-bit Fibonacci LFSR, 0 DSPs)
    // Taps at bits 16,13,11,6 ([0],[3],[5],[10]); seed 0x7FFF when !star_enable.
    // -------------------------------------------------------------------------
    reg [15:0] star_lfsr;
    reg [13:0] star_vb_rem;
    reg [1:0]  star_sf;

    wire        star_lfsr_fb   = star_lfsr[0] ^ star_lfsr[3] ^ star_lfsr[5] ^ star_lfsr[10];
    wire [15:0] star_lfsr_next = {star_lfsr_fb, star_lfsr[15:1]};
    wire        star_in_box    = active_line && (h_cnt >= 9'd16) && (h_cnt < 9'd272);

    reg [13:0] star_vb_target;
    always @* begin
        case (video_latch[2:0])
            3'd0: star_vb_target = 14'd8192;
            3'd1: star_vb_target = 14'd8193;
            3'd2: star_vb_target = 14'd8194;
            3'd3: star_vb_target = 14'd8195;
            3'd4: star_vb_target = 14'd8188;
            3'd5: star_vb_target = 14'd8189;
            3'd6: star_vb_target = 14'd8190;
            3'd7: star_vb_target = 14'd8191;
        endcase
    end

    always @(posedge video_clk or negedge reset_n) begin
        if (!reset_n) begin
            star_lfsr   <= 16'h7FFF;
            star_vb_rem <= 14'd0;
            star_sf     <= 2'd0;
        end else if (!star_enable) begin
            star_lfsr   <= 16'h7FFF;
            star_vb_rem <= 14'd0;
        end else if (star_in_box) begin
            star_lfsr <= star_lfsr_next;
        end else if ((raster_line == 9'd224) && (h_cnt == 9'd0)) begin
            star_sf     <= video_latch[4:3];
            star_vb_rem <= star_vb_target;
        end else if (star_vb_rem != 14'd0) begin
            star_lfsr   <= star_lfsr_next;
            star_vb_rem <= star_vb_rem - 14'd1;
        end
    end

    wire       star_match  = ((star_lfsr & 16'hFA14) == 16'h7800);
    wire [1:0] star_set    = {star_lfsr[10], star_lfsr[8]};
    wire       star_set_ok = star_set[1] ? (star_set[0] == star_sf[1]) : (star_set[0] == star_sf[0]);
    wire [5:0] star_color  = {~star_lfsr[3], ~star_lfsr[1], ~star_lfsr[0],
                              ~star_lfsr[7], ~star_lfsr[6], ~star_lfsr[5]};
    wire       star_hit    = star_enable && star_in_box && star_match && star_set_ok &&
                             (star_color != 6'd0);

    // -------------------------------------------------------------------------
    // Main video pipeline (tilemap, sprite FSM, line buffers, final pixel mux)
    // -------------------------------------------------------------------------
    reg [7:0] tile_gfx_byte;
    reg [5:0] tile_color_d1;
    reg [1:0] tile_bit_d1;
    reg       active_d1;
    reg [8:0] x_d1;
    reg [7:0] y_d1;
    reg [10:0] spr_clr_cnt;
    reg [11:0] spr_read_raw_d1;
    wire       spr_opaque_d1 = (spr_read_raw_d1[11:4] == {1'b1, y_d1[7:1]});
    wire [3:0] spr_clut_d1   = spr_read_raw_d1[3:0];
    reg        star_hit_d1;
    reg [5:0] star_color_d1;

    wire [2:0] tile_px_x = flip_screen ? (3'd7 - h_cnt[2:0]) : h_cnt[2:0];
    wire [2:0] tile_px_y = flip_screen ? (3'd7 - cur_y[2:0]) : cur_y[2:0];
    wire [11:0] tile_gfx_addr = {1'b0, cur_tile_code, ~tile_px_x[2], tile_px_y};
    wire [1:0]  tile_bit_idx  = 2'd3 - tile_px_x[1:0];

    wire [1:0] tile_px_val   = {tile_gfx_byte[3'd4 + {1'b0, tile_bit_d1}], tile_gfx_byte[{1'b0, tile_bit_d1}]};
    wire [3:0] tile_clut_val = tile_clut[{tile_color_d1, tile_px_val}][3:0];

    wire disp_bank = cur_y[0];
    wire draw_bank = ~cur_y[0];
    wire disp_active = active_line && (h_cnt < 9'd288);

    wire        spr_we    = !spr_clr_cnt[10] || sp_write_en;
    wire [9:0]  spr_waddr = !spr_clr_cnt[10] ? spr_clr_cnt[9:0] : {draw_bank, sp_write_x};
    wire [11:0] spr_wdat  = !spr_clr_cnt[10] ? 12'd0 : {1'b1, next_y[7:1], sp_clut_val};

    // Single-BSRAM SDPB sprite line buffer (pure 1R / 1W, zero Read-Before-Write)
    always @(posedge video_clk) begin
        if (spr_we)
            spr_buf[spr_waddr] <= spr_wdat;
    end

    always @(posedge video_clk) begin
        spr_read_raw_d1 <= spr_buf[{disp_bank, (h_cnt < 9'd288) ? h_cnt : 9'd0}];
    end

    always @(posedge video_clk or negedge reset_n) begin
        if (!reset_n) begin
            tile_req_code_d  <= 1'b0;
            tile_req_color_d <= 1'b0;
            next_tile_code   <= 7'd0;
            next_tile_color  <= 6'd0;
            cur_tile_code    <= 7'd0;
            cur_tile_color   <= 6'd0;
            tile_gfx_byte    <= 8'd0;
            tile_color_d1    <= 6'd0;
            tile_bit_d1      <= 2'd0;
            active_d1        <= 1'b0;
            x_d1             <= 9'd0;
            y_d1             <= 8'd0;
            spr_clr_cnt      <= 11'h400;
            star_hit_d1      <= 1'b0;
            star_color_d1    <= 6'd0;
            sp_state         <= SP_IDLE;
            sp_idx           <= 6'd0;
            sp_sy_raw        <= 8'd0;
            sp_flags         <= 8'd0;
            sp_code          <= 7'd0;
            sp_color         <= 6'd0;
            sp_sx_lo         <= 8'd0;
            sp_sx_hi         <= 2'd0;
            sp_dy            <= 5'd0;
            sp_sub_x         <= 6'd0;
            sp_ram_valid     <= 1'b0;
            sp_ram_dest      <= SP_IDLE;
            sp_gfx_byte      <= 8'd0;
            sp_draw_d1       <= 1'b0;
            sp_bit_idx_d1    <= 2'd0;
            sp_color_d1      <= 6'd0;
            sp_draw_x_d1     <= 11'sd0;
            pixel_valid      <= 1'b0;
            pixel_x          <= 9'd0;
            pixel_y          <= 8'd0;
            pixel_code       <= 7'b1_000000;
        end else begin
            // -----------------------------------------------------------------
            // Tilemap pipeline
            // -----------------------------------------------------------------
            tile_req_code_d  <= tile_req_code;
            tile_req_color_d <= tile_req_color;
            if (tile_req_code_d)  next_tile_code  <= video_ram_data[6:0];
            if (tile_req_color_d) next_tile_color <= video_ram_data[5:0];

            if (h_cnt[2:0] == 3'd7) begin
                cur_tile_code  <= next_tile_code;
                cur_tile_color <= next_tile_color;
            end

            tile_gfx_byte <= tile_gfx[tile_gfx_addr];
            tile_color_d1 <= cur_tile_color;
            tile_bit_d1   <= tile_bit_idx;
            active_d1     <= disp_active;
            x_d1          <= h_cnt;
            y_d1          <= cur_y;

            star_hit_d1   <= star_hit;
            star_color_d1 <= star_color;

            if (raster_line == 9'd224 && h_cnt == 9'd0)
                spr_clr_cnt <= 11'd0;
            else if (!spr_clr_cnt[10])
                spr_clr_cnt <= spr_clr_cnt + 11'd1;

            // -----------------------------------------------------------------
            // Final pixel composition (Tile > Sprite > Starfield > Black)
            // -----------------------------------------------------------------
            pixel_valid <= active_d1;
            pixel_x     <= x_d1;
            pixel_y     <= y_d1;
            if (tile_clut_val != 4'hF)
                pixel_code <= {1'b0, 2'b01, tile_clut_val};      // Palette 16..31 (Tile)
            else if (spr_opaque_d1)
                pixel_code <= {1'b0, 2'b00, spr_clut_d1};        // Palette 0..15 (Sprite)
            else if (star_hit_d1)
                pixel_code <= {1'b1, star_color_d1};             // Starfield RGB222
            else
                pixel_code <= 7'b1_000000;                       // Pure black

            // -----------------------------------------------------------------
            // Sprite evaluation & rendering FSM
            // -----------------------------------------------------------------
            sp_ram_valid <= sp_ram_req && !tile_ram_busy;
            sp_ram_dest  <= sp_state;

            if (sp_ram_valid) begin
                case (sp_ram_dest)
                    SP_REQ_SY:    sp_sy_raw <= video_ram_data;
                    SP_REQ_FLAGS: sp_flags  <= video_ram_data;
                    SP_REQ_CODE:  sp_code   <= video_ram_data[6:0];
                    SP_REQ_COLOR: sp_color  <= video_ram_data[5:0];
                    SP_REQ_SXLO:  sp_sx_lo  <= video_ram_data;
                    SP_REQ_SXHI:  sp_sx_hi  <= video_ram_data[1:0];
                    default: ;
                endcase
            end

            // Sprite GFX read pipeline (block writing past h_cnt == 383 into flipped bank)
            sp_draw_d1    <= (sp_state == SP_DRAW) && (h_cnt != 9'd383);
            sp_gfx_byte   <= sprite_gfx[sp_gfx_addr];
            sp_bit_idx_d1 <= sp_bit_idx;
            sp_color_d1   <= sp_color;
            sp_draw_x_d1  <= sp_sx_pos + $signed({5'd0, sp_sub_x});

            // Start sprite evaluation for next_y at h_cnt == 0
            if (h_cnt == 9'd0) begin
                sp_idx <= 6'd0;
                if (next_line_visible)
                    sp_state <= SP_REQ_SY;
                else
                    sp_state <= SP_DONE;
            end else begin
                case (sp_state)
                    SP_REQ_SY:    if (!tile_ram_busy) sp_state <= SP_REQ_FLAGS;
                    SP_REQ_FLAGS: begin
                        if (sp_ram_valid && (sp_ram_dest == SP_REQ_SY) && !sp_sy_could_vis) begin
                            if (sp_idx == 6'd63) begin
                                sp_state <= SP_DONE;
                            end else begin
                                sp_idx   <= sp_idx + 6'd1;
                                sp_state <= SP_REQ_SY;
                            end
                        end else if (!tile_ram_busy) begin
                            sp_state <= SP_CHK_VIS;
                        end
                    end
                    SP_CHK_VIS: begin
                        // Evaluate visibility on the same cycle sp_flags latches from sp_ram_valid
                        if (sp_ram_valid && (sp_ram_dest == SP_REQ_FLAGS)) begin
                            if (sp_vis) begin
                                sp_dy    <= sp_dy_s[4:0];
                                sp_state <= SP_REQ_CODE;
                            end else if (sp_idx == 6'd63) begin
                                sp_state <= SP_DONE;
                            end else begin
                                sp_idx   <= sp_idx + 6'd1;
                                sp_state <= SP_REQ_SY;
                            end
                        end
                    end
                    SP_REQ_CODE:  if (!tile_ram_busy) sp_state <= SP_REQ_COLOR;
                    SP_REQ_COLOR: if (!tile_ram_busy) sp_state <= SP_REQ_SXLO;
                    SP_REQ_SXLO:  if (!tile_ram_busy) sp_state <= SP_REQ_SXHI;
                    SP_REQ_SXHI:  if (!tile_ram_busy) sp_state <= SP_WAIT_SXHI;
                    SP_WAIT_SXHI: begin
                        sp_sub_x <= 6'd0;
                        sp_state <= SP_DRAW;
                    end
                    SP_DRAW: begin
                        if (sp_sub_x == (sp_sizex ? 6'd31 : 6'd15)) begin
                            if (sp_idx == 6'd63)
                                sp_state <= SP_DONE;
                            else begin
                                sp_idx   <= sp_idx + 6'd1;
                                sp_state <= SP_REQ_SY;
                            end
                        end else begin
                            sp_sub_x <= sp_sub_x + 6'd1;
                        end
                    end
                    default: ; // SP_IDLE, SP_DONE
                endcase
            end
        end
    end
endmodule

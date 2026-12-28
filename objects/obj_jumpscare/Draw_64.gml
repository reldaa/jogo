if (!sprite_exists(spr)) exit;

var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();

var offset_x = random_range(-tremor, tremor);
var offset_y = random_range(-tremor, tremor);

var scale_x = gui_w / sprite_get_width(spr);
var scale_y = gui_h / sprite_get_height(spr);
var scale = max(scale_x, scale_y);

var cx = gui_w * 0.5 + offset_x;
var cy = gui_h * 0.5 + offset_y;

draw_sprite_ext(spr, image_index, cx, cy, scale, scale, 0, c_white, 1);

var total_frames = sprite_get_number(spr);
image_index += sprite_get_speed(spr) / game_get_speed(gamespeed_fps);

if (image_index >= total_frames && tocar_uma_vez) {
    image_index = total_frames - 1;
}

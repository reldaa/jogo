target = obj_player;

cam_w = 854;
cam_h = 480;

view_enabled = true;
view_visible[0] = true;
camera_set_view_size(view_camera[0], cam_w, cam_h);

cam_x = 0;
cam_y = 0;

// Look-ahead horizontal
look_ahead = 0;
look_speed = 0.06;

// Look-ahead manual
look_ahead_max = 240;
look_ahead_y_max = 190;

manual_look_x = 0;
manual_look_y = 0;

look_ahead_y = 0;
look_ahead_x = 0;

// Deadzone vertical
deadzone_y = 40;

// Suavização
smooth_x = 0.10;
smooth_y = 0.08;
smooth_look = 0.06;
smooth_look_y = 0.04;

angulo = 0;

display_set_gui_size(cam_w, cam_h);

//audio_play_sound(snd_fase1, 20, 1, 0.2);

var _mx = mouse_x - cam_x;
var _my = mouse_y - cam_y;

draw_text(500, 60, string(_mx) + ", " + string(_my));
if (!instance_exists(target)) {
    show_message("deu merda");
    exit;
}

#region DIREÇÃO DO JOGADOR

var dir_x = 0;
var dir_y = 0;

if (variable_instance_exists(target, "velh")) {
    dir_x = sign(target.velh);
}

if (variable_instance_exists(target, "velv")) {
    dir_y = sign(target.velv);
}

#endregion

#region LOOK-AHEAD MANUAL

var input_x = target.camera_dirX;
var input_y = target.camera_dirY;

// Calcula a posição desejada da câmera
var desired_look = input_x * look_ahead_max;
var desired_look_y = -input_y * look_ahead_y_max;

// Suavização
manual_look_x = lerp(manual_look_x, desired_look, smooth_look);
manual_look_y = lerp(manual_look_y, desired_look_y, smooth_look_y);

#endregion

#region LOOK-AHEAD HORIZONTAL

var desired_look = dir_x * look_ahead_max + manual_look_x;

desired_look = clamp(desired_look, -look_ahead_max, look_ahead_max);

look_ahead = lerp(look_ahead, desired_look, smooth_look);

#endregion

#region LOOK-AHEAD VERTICAL

var desired_look_y = dir_y * look_ahead_y_max + manual_look_y;

desired_look_y = clamp(desired_look_y, -look_ahead_y_max, look_ahead_y_max);

look_ahead_y = lerp(look_ahead_y, desired_look_y, smooth_look_y);
#endregion

#region MOVIMENTO HORIZONTAL
var target_x = target.x + manual_look_x - cam_w * 0.5;

cam_x = lerp(cam_x, target_x, smooth_x);
#endregion

#region MOVIMENTO VERTICAL

var center_y = cam_y + cam_h * 0.5 + manual_look_y;

var diff_y = target.y - center_y;

if (abs(diff_y) > deadzone_y) {
    var target_y = target.y - sign(diff_y) * deadzone_y - cam_h * 0.5 - manual_look_y;

    cam_y = lerp(cam_y, target_y, smooth_y);
}
#endregion

#region LIMITES DA ROOM

cam_x = clamp(cam_x, 0, max(0, room_width - cam_w));
cam_y = clamp(cam_y, 0, max(0, room_height - cam_h));

#endregion

#region PIXEL PERFECT

camera_set_view_pos(view_camera[0], round(cam_x), round(cam_y));

#endregion

// Verifica se o jogador ainda está dentro da plataforma
var _player = collision_rectangle(
    x-(sprite_width/2)*image_xscale,
    y-(sprite_height/2)*image_yscale,
    x+(sprite_width/2)*image_xscale,
    y+(sprite_height/2)*image_yscale,
    obj_player,
    false,
    true
);

if (_player != noone) {
    // Ainda tem alguém dentro: tenta novamente em alguns frames
    alarm[1] = 5;
} else {
    // Pode reaparecer normalmente
    estado = 0;

    mask_index = mascara_original;
    visible = true;

    tempo_tremor = 0;
    angle = 0;
	scr_dl_occluser();
}
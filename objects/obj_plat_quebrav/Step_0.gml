// Detecta se o jogador está sobre a plataforma
var _player = collision_rectangle(
    bbox_left,
    bbox_top - 4,
    bbox_right,
    bbox_top + 2,
    obj_player,
    false,
    true
);

// Começa a contagem quando o jogador pisa
if (estado == 0 && _player != noone) {
    estado = 1;
    alarm[0] = tempo_sumir * room_speed;
}

// Efeito visual de tremor
if (estado == 1) {
    tempo_tremor++;

    angle = sin(tempo_tremor * 1.5) * 2;
} else {
    angle = 0;
}
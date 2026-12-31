if (!instance_exists(obj_player)) exit;

// Atualizando estado
if (mouse_check_button(mb_right)) {
    estado = TOCHA.CONCENTRADA;
}
else if (mouse_check_button(mb_left)) {
    estado = TOCHA.CONTIDA;
}
else {
    estado = TOCHA.NORMAL;
}
// Determinando lado da tocha
var _lado = obj_player.escalax;

if (estado == TOCHA.CONCENTRADA) {
    _lado = mouse_x >= obj_player.x ? 1 : -1;
}

if (obj_player.naParede) {
    _lado = -obj_player.escalax;
}

// Atualizando posição
x = obj_player.x + 18 * _lado;
y = obj_player.y - 10;

// Atualizando direção
estados[TOCHA.CONCENTRADA].dir = point_direction(
    x, y, mouse_x, mouse_y
);

// Aplicando configurações
var _config = estados[estado];

size = _config.size;
str  = _config.str;
dir  = _config.dir;
fov  = _config.fov;
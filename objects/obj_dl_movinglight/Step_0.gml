if (!instance_exists(obj_player)) exit;

var _p = obj_player;

// Determinando lado da tocha
var _lado = _p.escalax;

if (estado == TOCHA.CONCENTRADA) {

    if (_p.mira_gamepad) {

        // Direção horizontal do analógico
        var _horizontal = dcos(_p.mira_dir);

        if (abs(_horizontal) > 0.1) {
            _lado = sign(_horizontal);
        }

    } else {

        // Direção horizontal do mouse
        _lado = mouse_x >= _p.x ? 1 : -1;

    }
}

// Evitando colocar a tocha dentro da parede
if (_p.naParede) {
    _lado = -_p.escalax;
}

// Atualizando posição
x = _p.x + 18 * _lado;
y = _p.y - 10;

// Atualizando direção da lanterna
if (_p.mira_gamepad) {

    estados[TOCHA.CONCENTRADA].dir = _p.mira_dir;

} else {

    estados[TOCHA.CONCENTRADA].dir = point_direction(
        x, y, mouse_x, mouse_y
    );

}

// Aplicando configurações
var _config = estados[estado];

size = _config.size;
str  = _config.str;
dir  = _config.dir;
fov  = _config.fov;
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

// Posição inicial e desejada da tocha
var _origem_x = _p.x;
var _origem_y = _p.y;

var _alvo_x = _p.x + 18 * _lado;
var _alvo_y = _p.y - 10;

// Começa no centro do jogador
x = _origem_x;
y = _origem_y;

// Procura a posição livre mais distante
var _dist = ceil(point_distance(
    _origem_x, _origem_y,
    _alvo_x, _alvo_y
));

for (var _i = 1; _i <= _dist; _i++) {

    var _t = _i / _dist;

    var _xx = lerp(_origem_x, _alvo_x, _t);
    var _yy = lerp(_origem_y, _alvo_y, _t);

    // Mantém uma margem de segurança
    if (collision_rectangle(
        _xx - 1, _yy - 1,
        _xx + 1, _yy + 1,
        obj_dl_occluder,
        false, false
    ) != noone) {
        break;
    }

    x = _xx;
    y = _yy;
}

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
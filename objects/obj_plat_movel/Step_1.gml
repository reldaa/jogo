if !global.pause {
var _t_ant = t;
var _dir_ant = dir;
var _x_ant = x;
var _y_ant = y;

var _dist = point_distance(x_ini, y_ini, x_fim, y_fim);
if (_dist > 0) {
    t += (spd / _dist) * dir;
    if (t >= 1) { t = 1; dir = -1; }
    if (t <= 0) { t = 0; dir =  1; }

    x = lerp(x_ini, x_fim, t);
    y = lerp(y_ini, y_fim, t);
}

dx = x - _x_ant;
dy = y - _y_ant;

// Resolva o contato lateral antes do Step do jogador.
if (dx != 0 && dy == 0) {
    var _p = instance_place(x, y, obj_player);
    if (_p != noone && _p.podemexer && !_p.morrendo) {
        var _livre = false;
        var _sentido = sign(dx);
        var _limite = ceil(abs(dx)) + 1;
        with (_p) {
            var _anterior = empurrao_plat;
            empurrao_plat = other.id;

            // Procura a primeira posição livre sem atravessar outra parede.
            for (var _i = 1; _i <= _limite; ++_i) {
                var _nx = x + _sentido * _i;
                if (bate_parede(_nx, y)) break;
                if (!place_meeting(_nx, y, other.id)) {
                    x = _nx;
                    _livre = true;
                    break;
                }
            }
            empurrao_plat = _anterior;
        }

        // Sem espaço para empurrar, recue em vez de esmagar o jogador.
        if (!_livre) {
            x = _x_ant;
            t = _t_ant;
            dir = -_dir_ant;
            dx = 0;
        }
    }
}
}

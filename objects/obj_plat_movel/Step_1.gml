if !global.pause {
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
}
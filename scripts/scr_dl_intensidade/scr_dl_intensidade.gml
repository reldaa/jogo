function scr_dl_intensidade(_x, _y, _ignorar = noone) {

    var _total = 0;
    var _count = instance_number(obj_dl_light);

    for (var _i = 0; _i < _count; _i++) {

        var _luz = instance_find(obj_dl_light, _i);

        if (_luz == noone) continue;

        // Distância até a fonte de luz
        var _dx = _x - _luz.x;
        var _dy = _y - _luz.y;

        var _dist2 = _dx * _dx + _dy * _dy;

        // Mesma atenuação utilizada pelo shader
        var _z = _luz.size;

        var _denom = sqrt(_dist2 + _z * _z)
                   - _z + 1 - _luz.str;

        var _intensidade = 1 / max(_denom, 0.001);

        // Verificação do cone de iluminação
        var _fov = clamp(_luz.fov, 0, 360);

        if (_fov <= 0) continue;

        if (_fov < 360 && _dist2 > 0) {

            var _angulo = point_direction(
                _luz.x, _luz.y, _x, _y
            );

            var _dif = abs(angle_difference(
                _angulo, _luz.dir
            ));

            var _metade = _fov * 0.5;

            if (_dif >= _metade) continue;

            _intensidade *= clamp(
                (1 - _dif / _metade) * 5,
                0, 1
            );
        }

        // Normal plana, equivalente à normal padrão do shader
        _intensidade *= 32 / sqrt(_dist2 + 1024);

        // Considera o canal mais forte da cor
        _intensidade *= max(
            colour_get_red(_luz.color),
            colour_get_green(_luz.color),
            colour_get_blue(_luz.color)
        ) / 255;

        // Desconsidera contribuições insignificantes
        if (_intensidade < 0.0001) continue;

        // Verifica se existe algum obstáculo
        var _bloqueado = false;

        if (instance_exists(_ignorar)) {

            with (_ignorar) {
                _bloqueado = collision_line(
                    _luz.x, _luz.y,
                    _x, _y,
                    obj_dl_occluder,
                    false, true
                ) != noone;
            }

        } else {

            _bloqueado = collision_line(
                _luz.x, _luz.y,
                _x, _y,
                obj_dl_occluder,
                false, false
            ) != noone;
        }

        if (_bloqueado) continue;

        // Soma a contribuição das luzes
        _total += _intensidade;

        if (_total >= 1) return 1;
    }

    return clamp(_total, 0, 1);
}

function scr_dl_iluminado(
    _x,
    _y,
    _minimo = 0.02,
    _ignorar = noone
) {
    return scr_dl_intensidade(
        _x, _y, _ignorar
    ) >= _minimo;
}

function scr_dl_exposicao(
    _x1,
    _x2,
    _y,
    _amostras = 5,
    _minimo = 0.02,
    _ignorar = noone
) {

    var _acesos = 0;

    _amostras = max(1, floor(_amostras));

    for (var _i = 0; _i < _amostras; _i++) {

        var _t = (_i + 0.5) / _amostras;

        var _px = lerp(_x1, _x2, _t);

        if (scr_dl_iluminado(
            _px, _y, _minimo, _ignorar
        )) {
            _acesos++;
        }
    }

    return _acesos / _amostras;
}
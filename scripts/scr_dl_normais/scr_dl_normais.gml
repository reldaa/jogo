/// Procura uma vez por sprite, inclusive quando o mapa não existe.
function dl_mapa_normal(_spr) {
    static _cache = {};
    var _nome = sprite_get_name(_spr) + "_n";
    var _mapa = _cache[$ _nome];
    if (!is_undefined(_mapa)) return _mapa;

    // O nome exato sempre tem prioridade. Mantém os recursos originais
    // do projeto sem renomear pastas, imagens ou metadados do editor.
    var _recurso = _nome;
    if (asset_get_type(_nome) != asset_sprite) {
        switch (_nome) {
            case "spr_player_fall_1_n": _recurso = "spr_player_fall_n"; break;
            case "spr_player_wall_n":   _recurso = "spr_player_wallhang_n"; break;
            // Os dez frames de caminhada e corrida são iguais nesta versão.
            case "spr_player_walk_n":   _recurso = "spr_player_run_n"; break;
        }
    }
    _mapa = -1;
    if (asset_get_type(_recurso) == asset_sprite) {
        var _id = asset_get_index(_recurso);
        if (sprite_exists(_id) && sprite_get_width(_id) == sprite_get_width(_spr)
        && sprite_get_height(_id) == sprite_get_height(_spr)) {
            _mapa = _id;
        }
    }
    _cache[$ _nome] = _mapa;
    return _mapa;
}

/// O canal A da surface identifica quem projeta a sombra neste pixel.
/// 0 = plano, 1..254 = projeção identificada, 255 = normal sem identificação.
function dl_id_sombra(_inst) {
    return normal_owners[$ string(_inst.id)] ?? 0;
}

function dl_desenhar_normal(_spr, _img, _x, _y, _sx, _sy, _ang, _alpha, _inst) {
    if (_spr == -1 || _alpha <= 0 || _sx == 0 || _sy == 0) return;
    // Descarta sprites fora da câmera antes de consultar texturas e reservar IDs.
    // Usa o desenho, pois a máscara de colisão pode ter outra forma ou estar vazia.
    if (_ang == 0) {
        var _left = _x - sprite_get_xoffset(_spr) * _sx;
        var _top = _y - sprite_get_yoffset(_spr) * _sy;
        var _right = _left + sprite_get_width(_spr) * _sx;
        var _bottom = _top + sprite_get_height(_spr) * _sy;
        if (max(_left, _right) <= camera_x || min(_left, _right) >= camera_x + render_width / world_scale_x
        || max(_top, _bottom) <= camera_y || min(_top, _bottom) >= camera_y + render_height / world_scale_y) return;
    }
    var _n = sprite_get_number(_spr);
    if (_n <= 0) return;
    var _frame = ((floor(_img) mod _n) + _n) mod _n;
    var _mapa = dl_mapa_normal(_spr);

    if (_mapa == -1 || _frame >= sprite_get_number(_mapa)) {
        // Só precisamos apagar normais que já foram desenhadas atrás deste sprite.
        if (!normal_has_pixels) return;
        shader_set_uniform_f(u_norm_owner, 0);
    } else {
        // Desenhar o sprite original mantém a origem e o recorte pelo alfa dele.
        // Converte as UVs entre páginas, mesmo com cortes automáticos diferentes.
        var _a = sprite_get_uvs(_spr, _frame);
        var _b = sprite_get_uvs(_mapa, _frame);
        var _w = sprite_get_width(_spr);
        var _h = sprite_get_height(_spr);
        var _du = (_b[2] - _b[0]) / max(_b[6] * _w, 0.00001);
        var _dv = (_b[3] - _b[1]) / max(_b[7] * _h, 0.00001);
        var _kx = _du * _w * _a[6] / max(_a[2] - _a[0], 0.0000001);
        var _ky = _dv * _h * _a[7] / max(_a[3] - _a[1], 0.0000001);
        shader_set_uniform_f(u_norm_uv, _kx, _ky,
            _b[0] + (_a[4] - _b[4]) * _du - _a[0] * _kx,
            _b[1] + (_a[5] - _b[5]) * _dv - _a[1] * _ky);
        shader_set_uniform_f(u_norm_bounds, _b[0], _b[1], _b[2], _b[3]);
        shader_set_uniform_f(u_norm_axes, sign(_sx), sign(_sy), dcos(_ang), dsin(_ang));
        texture_set_stage(s_norm_map, sprite_get_texture(_mapa, _frame));

        // O player projeta o próprio contorno. As plataformas usam outra instância.
        var _caster = noone;
        if (_inst != noone) {
            if (_inst.object_index == obj_player) _caster = _inst;
            else if (variable_instance_exists(_inst, "occluder")) _caster = _inst.occluder;
        }
        var _tag = 255;
        if (instance_exists(_caster) && normal_next_id < 255) {
            _tag = normal_next_id;
            normal_next_id += 1;
            normal_owners[$ string(_caster.id)] = _tag;
        }
        shader_set_uniform_f(u_norm_owner, _tag / 255);
        normal_has_pixels = true;
    }
    draw_sprite_ext(_spr, _frame, _x, _y, _sx, _sy, _ang, c_white, _alpha);
}

/// Repete apenas o desenho dos sprites do mundo, na ordem de profundidade.
/// Não executa eventos Draw de novo nem inclui as camadas de interface.
function dl_montar_normais(_cam) {
    normal_owners = {};
    normal_next_id = 1;
    normal_has_pixels = normal_tilemap != -1;
    if (!surface_set_target(normal_surface)) return;
    camera_apply(_cam);
    gpu_push_state();
    gpu_set_blendenable(false);
    gpu_set_alphatestenable(false);
    gpu_set_texfilter(false);

    if (normal_tilemap != -1) {
        draw_tilemap(normal_tilemap,
            layer_get_x(normal_layer_id) + tilemap_get_x(normal_tilemap),
            layer_get_y(normal_layer_id) + tilemap_get_y(normal_tilemap));

        // Atribui o ID do occluder ao terreno sem alterar RGB.
        // Alfa final = alfa anterior * ID/255. Pixels vazios continuam vazios.
        gpu_push_state();
        gpu_set_blendenable(true);
        gpu_set_colorwriteenable(false, false, false, true);
        gpu_set_blendmode_ext_sepalpha(bm_zero, bm_one, bm_dest_alpha, bm_zero);
        var _old_alpha = draw_get_alpha();
        var _walls = instance_number(obj_dl_occluder);
        for (var _k = 0; _k < _walls && normal_next_id < 255; ++_k) {
            var _wall = instance_find(obj_dl_occluder, _k);
            if (_wall == noone || !variable_instance_exists(_wall, "dl_terrain")) continue;
            if (_wall.bbox_right <= camera_x || _wall.bbox_bottom <= camera_y
            || _wall.bbox_left >= camera_x + camera_get_view_width(_cam)
            || _wall.bbox_top >= camera_y + camera_get_view_height(_cam)) continue;
            normal_owners[$ string(_wall.id)] = normal_next_id;
            draw_set_alpha(normal_next_id / 255);
            draw_rectangle(_wall.bbox_left, _wall.bbox_top,
                           _wall.bbox_right, _wall.bbox_bottom, false);
            normal_next_id++;
        }
        draw_set_alpha(_old_alpha);
        gpu_pop_state();
    }
    shader_set(shd_dl_norm);

    var _layers = layer_get_all();
    array_sort(_layers, function(_a, _b) {
        return layer_get_depth(_b) - layer_get_depth(_a);
    });
    for (var _i = 0; _i < array_length(_layers); ++_i) {
        var _layer = _layers[_i];
        if (_layer == normal_layer_id || !layer_get_visible(_layer)
        || layer_get_depth(_layer) < depth) continue;
        var _elements = layer_get_all_elements(_layer);
        for (var _j = 0; _j < array_length(_elements); ++_j) {
            var _el = _elements[_j];
            var _type = layer_get_element_type(_el);
            if (_type == layerelementtype_sprite) {
                dl_desenhar_normal(layer_sprite_get_sprite(_el), layer_sprite_get_index(_el),
                    layer_sprite_get_x(_el) + layer_get_x(_layer),
                    layer_sprite_get_y(_el) + layer_get_y(_layer),
                    layer_sprite_get_xscale(_el), layer_sprite_get_yscale(_el),
                    layer_sprite_get_angle(_el), layer_sprite_get_alpha(_el), noone);
                continue;
            }
            if (_type != layerelementtype_instance) continue;
            var _obj = layer_instance_get_instance(_el);
            if (!instance_exists(_obj) || !_obj.visible || _obj.sprite_index == -1) continue;

            // O terreno já foi desenhado pelo tilemap. Preserve as normais.
            if (normal_tilemap != -1 && (_obj.object_index == obj_parede
            || _obj.object_index == obj_morte)) continue;

            // Os dois Draw personalizados do projeto usam escalas/ângulos próprios.
            if (_obj.object_index == obj_player) {
                dl_desenhar_normal(_obj.sprite_index, _obj.image_index, _obj.x, _obj.y,
                    _obj.escalax * _obj.squash_x, _obj.squash_y, 0, 1, _obj);
            } else if (_obj.object_index == obj_plat_quebrav) {
                dl_desenhar_normal(_obj.sprite_index, _obj.image_number, _obj.x, _obj.y,
                    _obj.image_xscale, _obj.image_yscale, _obj.angle, 1, _obj);
            } else {
                dl_desenhar_normal(_obj.sprite_index, _obj.image_index, _obj.x, _obj.y,
                    _obj.image_xscale, _obj.image_yscale, _obj.image_angle, _obj.image_alpha, _obj);
            }
        }
    }
    shader_reset();
    gpu_pop_state();
    surface_reset_target();
}

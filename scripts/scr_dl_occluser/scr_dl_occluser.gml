function scr_dl_occluser() {

    // Evita duplicar occluders
    if (!variable_instance_exists(id, "occluder")
    || !instance_exists(occluder)) {

        occluder = instance_create_layer(
            x, y,
            "occluders",
            obj_dl_occluder
        );
    }

    // Dimensões reais da colisão
    var _w = bbox_right - bbox_left;
    var _h = bbox_bottom - bbox_top;

    // Centro real da colisão
    var _cx = (bbox_left + bbox_right) * 0.5;
    var _cy = (bbox_top + bbox_bottom) * 0.5;

    // Atualizando posição
    occluder.x = _cx;
    occluder.y = _cy;

    // Atualizando dimensões
    occluder.image_xscale =
        _w / sprite_get_width(occluder.sprite_index);

    occluder.image_yscale =
        _h / sprite_get_height(occluder.sprite_index);

    if (object_index == obj_parede || object_index == obj_morte) {
        occluder.dl_terrain = true;
    }
    occluder.visible = false;
}
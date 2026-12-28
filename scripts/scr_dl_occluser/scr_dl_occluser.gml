function scr_dl_occluser() {
    occluder = instance_create_layer(x, y, "occluders", obj_dl_occluder);

    // Dimensões
    occluder.image_xscale = image_xscale * sprite_get_width(sprite_index)
        / sprite_get_width(occluder.sprite_index);

    occluder.image_yscale = image_yscale * sprite_get_height(sprite_index)
        / sprite_get_height(occluder.sprite_index);

    // Origem
    var _ox = sprite_get_xoffset(sprite_index);
    var _oy = sprite_get_yoffset(sprite_index);

    // Posicionamento
    occluder.x = x - _ox * image_xscale;
    occluder.y = y - _oy * image_yscale;

    occluder.visible = false;
}
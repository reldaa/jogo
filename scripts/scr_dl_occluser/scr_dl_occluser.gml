function scr_dl_occluser() {
    occluder = instance_create_layer(x, y, "occluders", obj_dl_occluder);

    // Dimensões do sprite original
    var _w = sprite_get_width(sprite_index);
    var _h = sprite_get_height(sprite_index);

    // Origem do sprite original
    var _ox = sprite_get_xoffset(sprite_index);
    var _oy = sprite_get_yoffset(sprite_index);

    // Escala do occluder
    occluder.image_xscale = image_xscale * _w / sprite_get_width(occluder.sprite_index);
    occluder.image_yscale = image_yscale * _h / sprite_get_height(occluder.sprite_index);

    // Centralização do occluder
    occluder.x = x + (_w / 2 - _ox) * image_xscale;
    occluder.y = y + (_h / 2 - _oy) * image_yscale;

    occluder.visible = false;
	occluder.pai = self;
}
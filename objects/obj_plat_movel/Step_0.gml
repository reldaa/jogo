if !global.pause {
if (dx != 0 && dy != 0) {
    var _p = instance_place(x, y, obj_player);
    if (_p != noone && _p.podemexer) {
        // Só empurra se o player estiver na frente do movimento da plataforma
        var _empurra = (dx < 0 && _p.bbox_right <= bbox_left + abs(dx) + 2)
                    || (dx > 0 && _p.bbox_left  >= bbox_right - abs(dx) - 2);

        if (_empurra && _p.bbox_bottom > bbox_top + 2 && _p.bbox_top < bbox_bottom - 2) {
            with (_p) {
                move_and_collide(other.dx, 0, obj_parede, 4);
            }
        }
    }
}

occluder.x = x;
occluder.y = y;
}
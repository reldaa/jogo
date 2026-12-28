var _x = 160;
var _y = 130;
var _raio = 6;

// Fundo
draw_set_color(c_gray);
draw_circle(_x, _y, _raio * 5, false);

// Preenchimento
if (instance_exists(target) && target.dash_charge > 0) {
    draw_set_color(c_aqua);

    var _ang = target.dash_charge * 360;

    draw_primitive_begin(pr_trianglefan);
    draw_vertex(_x, _y);

    for (var i = 0; i <= ceil(_ang / 5); i++) {
        var _a = -90 + min(i * 5, _ang);

        draw_vertex(
            _x + lengthdir_x(_raio * 5, _a),
            _y + lengthdir_y(_raio * 5, _a)
        );
    }

    draw_primitive_end();
}

// Contorno
draw_set_color(c_white);
draw_circle(_x, _y, _raio * 5, true);
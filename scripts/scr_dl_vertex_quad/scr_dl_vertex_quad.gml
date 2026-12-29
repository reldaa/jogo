/// @function scr_dl_vertex_quad(vb, x1, y1, x2, y2, tag)
/// @description Appends a two-triangle diagonal shadow quad to a vertex buffer.
function scr_dl_vertex_quad(_vb, _x1, _y1, _x2, _y2, _tag = 0) {
    // Upper triangle. Z > 1 marks vertices that the shadow vertex shader extends.
    vertex_position_3d(_vb, _x1, _y1, 0);
    vertex_colour(_vb, _tag, 1);
    vertex_position_3d(_vb, _x1, _y1, 2);
    vertex_colour(_vb, _tag, 1);
    vertex_position_3d(_vb, _x2, _y2, 1);
    vertex_colour(_vb, _tag, 1);

    // Lower triangle.
    vertex_position_3d(_vb, _x1, _y1, 2);
    vertex_colour(_vb, _tag, 1);
    vertex_position_3d(_vb, _x2, _y2, 1);
    vertex_colour(_vb, _tag, 1);
    vertex_position_3d(_vb, _x2, _y2, 3);
    vertex_colour(_vb, _tag, 1);
}

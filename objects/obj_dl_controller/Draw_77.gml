/// obj_dl_controller : Draw Post
if (!surface_exists(application_surface)) exit;

// output_width/output_height = 0 means use the current game window size.
var _window_width = max(1, window_get_width());
var _window_height = max(1, window_get_height());
var _draw_width = (output_width > 0) ? output_width : _window_width;
var _draw_height = (output_height > 0) ? output_height : _window_height;

var _surface_width = max(1, surface_get_width(application_surface));
var _surface_height = max(1, surface_get_height(application_surface));
var _previous_world_matrix = matrix_get(matrix_world);

matrix_set(matrix_world, matrix_build_identity());
gpu_set_blendmode_ext(bm_one, bm_zero);
draw_surface_ext(
    application_surface,
    output_x,
    output_y,
    _draw_width / _surface_width,
    _draw_height / _surface_height,
    0,
    c_white,
    1
);
gpu_set_blendmode(bm_normal);
matrix_set(matrix_world, _previous_world_matrix);

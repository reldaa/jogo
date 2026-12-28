/// obj_dl_controller : Draw

if (!surface_exists(application_surface)) exit;

// Some targets create the application surface after object Create.
if (resize_application_surface && !application_surface_configured) {
    surface_resize(application_surface, render_width, render_height);
    application_surface_configured = true;
}

if (!surface_exists(normal_surface)) {
    normal_surface = surface_create(render_width, render_height);
    surface_set_target(normal_surface);
    draw_clear_alpha(c_white, 0);
    surface_reset_target();
}
if (!surface_exists(light_surface)) {
    light_surface = surface_create(render_width, render_height);
}

var _camera_id = view_camera[camera_view];

if (_camera_id == -1) {
    show_debug_message("[Dynamic Lighting] Camera not found!");
    exit;
}

// Captura a posição ATUAL da câmera.
camera_x = camera_get_view_x(_camera_id);
camera_y = camera_get_view_y(_camera_id);

// Atualiza a escala da câmera.
world_scale_x = render_width /
    max(1, camera_get_view_width(_camera_id));

world_scale_y = render_height /
    max(1, camera_get_view_height(_camera_id));

var _previous_world_matrix = matrix_get(matrix_world);
// Use identity WORLD while retaining GameMaker's active VIEW/PROJECTION
// matrices. The camera already converts world coordinates to surface pixels.
matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, 1));

var _app_width = max(1, surface_get_width(application_surface));
var _app_height = max(1, surface_get_height(application_surface));
// Scale the application surface to the world-space dimensions of the camera.
var _app_draw_scale_x = (render_width / _app_width) / world_scale_x;
var _app_draw_scale_y = (render_height / _app_height) / world_scale_y;

// The lighting surface itself is render_width × render_height, so its scale
// back into the camera's world rectangle is the inverse of world_scale.
var _light_draw_scale_x = 1 / max(world_scale_x, 0.0001);
var _light_draw_scale_y = 1 / max(world_scale_y, 0.0001);

// 1) Add optional flat-normal sprites to the normal surface.
//    Detailed normal maps can instead be painted in the configured Normal layer.
if (normal_object_index != -1 && object_exists(normal_object_index) && surface_exists(normal_surface)) {
    surface_set_target(normal_surface);
    shader_set(shd_dl_norm);

    var _normal_count = instance_number(normal_object_index);
    for (var _n = 0; _n < _normal_count; ++_n) {
        var _normal_instance = instance_find(normal_object_index, _n);
        if (_normal_instance != noone) {
            with (_normal_instance) draw_self();
        }
    }

    shader_reset();
    surface_reset_target();
}

// 2) Build the illuminated image on a separate surface.
surface_set_target(light_surface);

camera_apply(_camera_id);

draw_clear_alpha(c_black, 0);

// Ambient contribution. Background layers can keep alpha disabled, so they are not lit.
draw_surface_ext(application_surface, camera_x, camera_y, _app_draw_scale_x, _app_draw_scale_y, 0, c_white, ambient_alpha);

// 3) Each light gets its own shadow mask and lighting pass.
var _light_count = instance_number(obj_dl_light);
for (var _l = 0; _l < _light_count; ++_l) {
    var _light = instance_find(obj_dl_light, _l);
    if (_light == noone) continue;

    // Draw shadow mask for this light.
    if (occluder_count > 0) {
        gpu_set_blendmode_ext_sepalpha(bm_zero, bm_one, bm_one, bm_one);
        shader_set(shd_dl_shadow);
        shader_set_uniform_f(u_shadow_pos, _light.x, _light.y);
        vertex_submit(shadow_vertex_buffer, pr_trianglelist, -1);
        shader_reset();
    }

    // Add the light only where the shadow mask allows it.
    gpu_set_blendmode_ext_sepalpha(bm_inv_dest_alpha, bm_one, bm_zero, bm_zero);
    shader_set(shd_dl_light);
    shader_set_uniform_f(u_light_pos, _light.x, _light.y);
    shader_set_uniform_f(u_light_size, _light.size);
    shader_set_uniform_f(u_light_str, _light.str);
    shader_set_uniform_f(u_light_fov, _light.fov);
    shader_set_uniform_f(u_light_dir, _light.dir);

    texture_set_stage(u_light_nmap, surface_get_texture(normal_surface));
    draw_surface_ext(application_surface, camera_x, camera_y, _app_draw_scale_x, _app_draw_scale_y, 0, _light.color, 1);
    shader_reset();
}

surface_reset_target();

// 4) Composite the lighting result over the original application surface.
matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, 1));
gpu_set_blendmode_ext(bm_dest_alpha, bm_inv_dest_alpha);
// light_surface is in render-pixel space. Draw it across the camera's world
// rectangle so the active camera maps it exactly over application_surface.
draw_surface_ext(
    light_surface,
    camera_x,
    camera_y,
    _light_draw_scale_x,
    _light_draw_scale_y,
    0,
    c_white,
    1
);
gpu_set_blendmode(bm_normal);

matrix_set(matrix_world, _previous_world_matrix);

/// obj_dl_controller : Create
/// All user-facing settings are Object Properties in the inspector.

// Sanitize values so invalid inspector values cannot create zero-sized surfaces.
render_width  = max(1, floor(render_width));
render_height = max(1, floor(render_height));
output_width  = max(0, floor(output_width));
output_height = max(0, floor(output_height));
camera_view   = clamp(floor(camera_view), 0, 7);
ambient_alpha = clamp(ambient_alpha, 0, 1);

// The controller owns these surfaces. Layer-script callbacks can execute in
// the context of another instance (for example, obj_robo), so keep an explicit
// controller ID for those callbacks instead of relying on their implicit self.
normal_surface = -1;
light_surface  = -1;
normal_saved_matrix = matrix_get(matrix_world);
global.__dl_controller_instance = id;

// Camera position is refreshed in Step and shared by all render passes.
camera_x = 0;
camera_y = 0;
camera_warning_shown = false;
world_scale_x = 1;
world_scale_y = 1;

// Resolve configurable object names once. They are refreshed in Step if changed.
occluder_object_cached_name = "";
occluder_object_index = -1;
normal_object_cached_name = "";
normal_object_index = -1;
occluder_count = 0;

// Shader uniforms.
u_light_pos   = shader_get_uniform(shd_dl_light, "u_pos");
u_light_size  = shader_get_uniform(shd_dl_light, "zz");
u_light_str   = shader_get_uniform(shd_dl_light, "u_str");
u_light_dir   = shader_get_uniform(shd_dl_light, "u_dir");
u_light_fov   = shader_get_uniform(shd_dl_light, "u_fov");
u_light_nmap  = shader_get_sampler_index(shd_dl_light, "u_nmap");
u_shadow_pos = shader_get_uniform(shd_dl_shadow, "u_pos");

// Shadow vertex buffer.
vertex_format_begin();
vertex_format_add_position_3d();
shadow_vertex_format = vertex_format_end();
shadow_vertex_buffer = vertex_create_buffer();

// The controller replaces GameMaker's automatic application-surface drawing.
application_surface_draw_enable(false);
application_surface_configured = false;
if (resize_application_surface && surface_exists(application_surface)) {
    surface_resize(application_surface, render_width, render_height);
    application_surface_configured = true;
}

// Background layers keep alpha at zero so the lighting blend affects world sprites,
// while background artwork remains unaffected. Set both layer names to "" to disable.
function dl_background_alpha_begin() {
    if (event_type == ev_draw && event_number == ev_draw_normal) {
        gpu_set_colorwriteenable(1, 1, 1, 0);
    }
}
function dl_background_alpha_end() {
    if (event_type == ev_draw && event_number == ev_draw_normal) {
        gpu_set_colorwriteenable(1, 1, 1, 1);
    }
}

if (alpha_begin_layer_name != "" && alpha_end_layer_name != "") {
    var _alpha_begin_id = layer_get_id(alpha_begin_layer_name);
    var _alpha_end_id = layer_get_id(alpha_end_layer_name);

    if (_alpha_begin_id != -1 && _alpha_end_id != -1) {
        layer_script_begin(_alpha_begin_id, dl_background_alpha_begin);
        layer_script_end(_alpha_end_id, dl_background_alpha_end);
    } else {
        show_debug_message("[Dynamic Lighting] Background alpha layers not found. Check alpha_begin_layer_name / alpha_end_layer_name.");
    }
}

// The Normal layer is rendered into a separate surface. Its tiles should contain
// normal-map pixels (not the regular colour artwork). GameMaker has already
// applied the active camera view/projection to this layer, so we must NOT apply
// camera_x/camera_y or world_scale a second time here.
function dl_normal_layer_begin() {
    // Layer-script callbacks execute in the context of whichever instance is
    // currently being drawn. Do not read controller variables from implicit self.
    if (event_type != ev_draw || event_number != ev_draw_normal) return;

    var _controller_id = global.__dl_controller_instance;
    if (!instance_exists(_controller_id)) return;

    with (_controller_id) {
        if (!surface_exists(normal_surface)) {
            normal_surface = surface_create(render_width, render_height);
        }

        normal_saved_matrix = matrix_get(matrix_world);
        //surface_set_target(normal_surface);

        // Keep GameMaker's active camera matrices unchanged. They already map
        // world coordinates into the render surface, including non-1:1 views.

        // Transparent pixels are interpreted by shd_dl_light as a flat normal.
        draw_clear_alpha(c_white, 0);
    }
}

function dl_normal_layer_end() {
    if (event_type != ev_draw || event_number != ev_draw_normal) return;

    var _controller_id = global.__dl_controller_instance;
    if (!instance_exists(_controller_id)) return;

    with (_controller_id) {
        surface_reset_target();
        matrix_set(matrix_world, normal_saved_matrix);
    }
}

normal_layer_id = (normal_layer_name == "") ? -1 : layer_get_id(normal_layer_name);
if (normal_layer_name != "" && normal_layer_id != -1) {
    layer_script_begin(normal_layer_id, dl_normal_layer_begin);
    layer_script_end(normal_layer_id, dl_normal_layer_end);
} else if (normal_layer_name != "") {
    show_debug_message("[Dynamic Lighting] Normal layer '" + normal_layer_name + "' was not found. Create it, change normal_layer_name, or set it to an empty string to disable normal-map capture.");
}

// Cache the configured object assets.
if (occluder_object_name != "") {
    occluder_object_index = asset_get_index(occluder_object_name);
    occluder_object_cached_name = occluder_object_name;
    if (occluder_object_index != -1 && !object_exists(occluder_object_index)) {
        show_debug_message("[Dynamic Lighting] '" + occluder_object_name + "' is not a valid object asset.");
        occluder_object_index = -1;
    }
}
if (normal_object_name != "") {
    normal_object_index = asset_get_index(normal_object_name);
    normal_object_cached_name = normal_object_name;
    if (normal_object_index != -1 && !object_exists(normal_object_index)) {
        show_debug_message("[Dynamic Lighting] '" + normal_object_name + "' is not a valid object asset.");
        normal_object_index = -1;
    }
}

if (show_debug) show_debug_overlay(1);

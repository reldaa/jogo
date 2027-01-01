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
occluder_count = 0;

// Shader uniforms.
u_light_pos   = shader_get_uniform(shd_dl_light, "u_pos");
u_light_size  = shader_get_uniform(shd_dl_light, "zz");
u_light_str   = shader_get_uniform(shd_dl_light, "u_str");
u_light_dir   = shader_get_uniform(shd_dl_light, "u_dir");
u_light_fov   = shader_get_uniform(shd_dl_light, "u_fov");
u_light_nmap  = shader_get_sampler_index(shd_dl_light, "u_nmap");
u_shadow_pos = shader_get_uniform(shd_dl_shadow, "u_pos");

u_shadow_view = shader_get_uniform(shd_dl_shadow, "u_view_rect");
s_norm_map    = shader_get_sampler_index(shd_dl_norm, "u_map");
u_norm_uv     = shader_get_uniform(shd_dl_norm, "u_uv");
u_norm_bounds = shader_get_uniform(shd_dl_norm, "u_bounds");
u_norm_axes   = shader_get_uniform(shd_dl_norm, "u_axes");
u_norm_owner  = shader_get_uniform(shd_dl_norm, "u_owner");

// Shadow vertex buffer. Red stores the caster ID for this frame.
vertex_format_begin();
vertex_format_add_position_3d();
vertex_format_add_colour();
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

// A layer de normais é desenhada manualmente apenas na normal_surface.
normal_layer_id = (normal_layer_name == "") ? -1 : layer_get_id(normal_layer_name);
normal_tilemap = -1;
if (normal_layer_id != -1) {
    normal_tilemap = layer_tilemap_get_id(normal_layer_id);
    if (normal_tilemap != -1) {
        layer_set_visible(normal_layer_id, false);
    }
}
if (normal_layer_name != "" && normal_tilemap == -1) {
    show_debug_message("[Dynamic Lighting] Tilemap ausente na layer " + normal_layer_name);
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

if (show_debug) show_debug_overlay(1);

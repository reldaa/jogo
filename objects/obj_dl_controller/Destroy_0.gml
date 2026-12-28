/// obj_dl_controller : Destroy
if (surface_exists(normal_surface)) surface_free(normal_surface);
if (surface_exists(light_surface)) surface_free(light_surface);
if (shadow_vertex_buffer != -1) vertex_delete_buffer(shadow_vertex_buffer);
application_surface_draw_enable(true);
if (variable_global_exists("__dl_controller_instance")
&& global.__dl_controller_instance == id) {
    global.__dl_controller_instance = noone;
}
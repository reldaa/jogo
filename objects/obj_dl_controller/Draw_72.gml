/// obj_dl_controller : Draw Begin
// Start each application-surface frame transparent. Background alpha is managed by layer scripts.
draw_clear_alpha(c_black, 0);

// Limpa a cada quadro, antes da camada opcional de normais e dos sprites.
if (!surface_exists(normal_surface)) {
    normal_surface = surface_create(render_width, render_height);
}
if (surface_exists(normal_surface) && surface_set_target(normal_surface)) {
    draw_clear_alpha(c_black, 0);
    surface_reset_target();
}

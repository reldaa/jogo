/// obj_dl_controller : Draw GUI
if (show_debug) {
    draw_set_color(c_white);
    draw_text(8, 8, "FPS: " + string(fps));
    draw_text(8, 24, "Lights: " + string(instance_number(obj_dl_light)));
    draw_text(8, 40, "Occluders: " + string(occluder_count));
}

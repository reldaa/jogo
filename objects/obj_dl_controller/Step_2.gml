var _camera_id = view_camera[camera_view];

if (_camera_id != -1) {
    camera_x = camera_get_view_x(_camera_id);
    camera_y = camera_get_view_y(_camera_id);

    var _camera_width = max(1, camera_get_view_width(_camera_id));
    var _camera_height = max(1, camera_get_view_height(_camera_id));

    world_scale_x = render_width / _camera_width;
    world_scale_y = render_height / _camera_height;

    camera_warning_shown = false;
}
else {
    camera_x = 0;
    camera_y = 0;

    if (!camera_warning_shown) {
        show_debug_message(
            "[Dynamic Lighting] Camera not found!"
        );

        camera_warning_shown = true;
    }
}
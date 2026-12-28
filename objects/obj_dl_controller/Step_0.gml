/// obj_dl_controller : Step

// Refresh camera coordinates. The selected camera view must be enabled in the room.
var _camera_id = view_camera[camera_view];
if (_camera_id != -1) {
    camera_x = camera_get_view_x(_camera_id);
    camera_y = camera_get_view_y(_camera_id);

    // Convert world coordinates into render-surface pixels. This lets the camera
    // view size differ from the internal render resolution without breaking the map.
    var _camera_width = max(1, camera_get_view_width(_camera_id));
    var _camera_height = max(1, camera_get_view_height(_camera_id));
    world_scale_x = render_width / _camera_width;
    world_scale_y = render_height / _camera_height;
    camera_warning_shown = false;
} else {
    camera_x = 0;
    camera_y = 0;
    world_scale_x = 1;
    world_scale_y = 1;
    if (!camera_warning_shown) {
        show_debug_message("[Dynamic Lighting] No active camera found for camera_view=" + string(camera_view) + ". Enable that room view or select the correct camera_view on obj_dl_controller.");
        camera_warning_shown = true;
    }
}

// Resolve object-name properties if the user changed them at runtime.
if (occluder_object_name != occluder_object_cached_name) {
    occluder_object_cached_name = occluder_object_name;
    occluder_object_index = (occluder_object_name == "") ? -1 : asset_get_index(occluder_object_name);
    if (occluder_object_index != -1 && !object_exists(occluder_object_index)) {
        show_debug_message("[Dynamic Lighting] '" + occluder_object_name + "' is not a valid object asset.");
        occluder_object_index = -1;
    }
}
if (normal_object_name != normal_object_cached_name) {
    normal_object_cached_name = normal_object_name;
    normal_object_index = (normal_object_name == "") ? -1 : asset_get_index(normal_object_name);
    if (normal_object_index != -1 && !object_exists(normal_object_index)) {
        show_debug_message("[Dynamic Lighting] '" + normal_object_name + "' is not a valid object asset.");
        normal_object_index = -1;
    }
}

// Rebuild the shadow geometry from the bounding boxes of all configured occluders.
// bbox_* already accounts for sprite origin, image_xscale and image_yscale.
occluder_count = 0;
vertex_begin(shadow_vertex_buffer, shadow_vertex_format);

if (occluder_object_index != -1 && object_exists(occluder_object_index)) {
    occluder_count = instance_number(occluder_object_index);

    for (var _i = 0; _i < occluder_count; ++_i) {
        var _wall = instance_find(occluder_object_index, _i);
        if (_wall == noone) continue;

        var _left   = _wall.bbox_left;
        var _top    = _wall.bbox_top;
        var _right  = _wall.bbox_right;
        var _bottom = _wall.bbox_bottom;

        // Diagonal 1.
        scr_dl_vertex_quad(shadow_vertex_buffer, _left, _top, _right, _bottom);
        // Diagonal 2.
        scr_dl_vertex_quad(shadow_vertex_buffer, _right, _top, _left, _bottom);
    }
}

vertex_end(shadow_vertex_buffer);


var _cam = view_camera[camera_view];

if (_cam != -1) {
    show_debug_message(
        "REAL CAMERA: " +
        string(obj_camera.cam_x) + ", " +
        string(obj_camera.cam_y)
    );

    show_debug_message(
        "DL CAMERA: " +
        string(camera_x) + ", " +
        string(camera_y)
    );
    show_debug_message(
        "PLAYER POSITION " +
        string(obj_player.x) + ", " +
        string(obj_player.y)
    );
}
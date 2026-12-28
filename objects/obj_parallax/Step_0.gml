if (instance_exists(obj_player)) {
    // Calcula o quanto o player andou desde o início
    var _dist_x = obj_camera.cam_x - inicio_x;

    for (var i = 0; i < array_length(camadas); i++) {
        var _layer_id = camadas[i][0];
        var _fator_x  = camadas[i][1];

        // Move a camada proporcionalmente apenas ao deslocamento do player
        layer_x(_layer_id, _dist_x * _fator_x);
    }
}

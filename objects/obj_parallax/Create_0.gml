// Guarda onde o player começou na fase para evitar pulos bruscos no início
inicio_x = obj_camera.cam_x;

// [ID da camada, velocidade_horizontal, velocidade_vertical]
// Quanto maior o número (ex: 0.9), mais parado o fundo fica em relação à tela (mais longe).
camadas = [
    [layer_get_id("parallax_darktrees"),       0.40, 0],
    [layer_get_id("parallax_trees"), 0.25, 0],
];

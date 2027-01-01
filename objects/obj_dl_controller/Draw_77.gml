if (!surface_exists(application_surface)) exit;

// Dimensões da janela
var _ww = max(1, window_get_width());
var _wh = max(1, window_get_height());

// Dimensões da resolução interna
var _sw = surface_get_width(application_surface);
var _sh = surface_get_height(application_surface);

// Maior escala possível mantendo a proporção
var _scale = min(_ww / _sw, _wh / _sh);

// Dimensões finais
var _dw = round(_sw * _scale);
var _dh = round(_sh * _scale);

// Centralização
var _dx = floor((_ww - _dw) / 2);
var _dy = floor((_wh - _dh) / 2);

// Salvando matriz
var _matrix = matrix_get(matrix_world);

matrix_set(matrix_world, matrix_build_identity());

// Limpa as áreas externas
draw_clear(c_black);

// Desenhando a imagem final
gpu_set_blendmode_ext(bm_one, bm_zero);

draw_surface_stretched(
    (keyboard_check(vk_f3) && surface_exists(normal_surface)) ? normal_surface : application_surface,
    _dx,
    _dy,
    _dw,
    _dh
);

gpu_set_blendmode(bm_normal);

matrix_set(matrix_world, _matrix);
#region Movimento
antigaspeed = image_speed;
// Velocidade
velh = 0;
velv = 0;
vel = 3;

// Física
grav = 0.24;
pulo_forca = 6;

// Estado
noChao = false;
podepular = true;
deusegundopulo = false;

// Velocidade máxima de queda
velv_max = 15;

//morrendo
voltando = false;
startX = x;
startY = y;
podemexer = true;

// dash
dashing = false;
dash_timer = 0;
dash_duracao = 12; // frames (~0.16s a 60 FPS)
dash_vel = 16;
dash_dir = 1;
dashCooldown = .8 * game_get_speed(gamespeed_fps);
canDash = true;

// Wall Jump
wall_jump_h = 4;           // Impulso horizontal
wall_jump_v = 6;          // Impulso vertical
wall_jump_lock = 12;       // Frames sem controle horizontal
wall_jump_timer = 0;
wall_dir = 0;
wall_jump_enabled = true;
wall_jumping = false;

// Wall Slide
naParede = false;
wall_slide_vel = 0;
wall_slide_accel = 0.015;
wall_slide_max = 3.5;
#endregion

#region Coyote Time

// Quantidade de frames permitidos após sair da plataforma
coyote_max = 6;
coyote_time = 0;

#endregion

#region Jump Buffer

// Quantidade de frames que o comando de pulo fica armazenado
buffer_max = 10;
buffer_time = 0;

#endregion

#region Bolachas

global.bolachas = 0;

#endregion

#region Controles

// nome: [controle do teclado, controle no gamepad]
controles = {
	// Movimentação
    left:				[ord("A"), gp_padl],
    right:				[ord("D"), gp_padr],
    up:					[vk_space, gp_face1],
	run:				[vk_shift, gp_face3],
	dash:				[ord("Q"), gp_shoulderl],
	// Tocha
	estadoConcentrado:	[mb_right, gp_shoulderrb],
	estadoBaixo:		[mb_left, gp_shoulderlb],
	// Menu
	pause:				[vk_escape, gp_start]
};

gamepad_slot = undefined;
deadzone = 0.25;



#endregion

#region Empurrão
escalax = 1;
empurrao_x = 0;
empurrao_y = 0;
empurrao_plat = noone;

bate_parede = function(_x, _y) {
    var _lista = ds_list_create();
    var _n = instance_place_list(_x, _y, obj_parede, _lista, false);
    var _bateu = false;

    for (var i = 0; i < _n; i++) {
        if (_lista[| i] != empurrao_plat) {
            _bateu = true;
            break;
        }
    }

    ds_list_destroy(_lista);
    return _bateu;
};
#endregion

#region Checkpoint
checkpoints = obj_checkpointHandler._instancias;
checkpointsChecados = [];
morrendo = false;

morte = function() {
	velh = 0;
	velv = 0;

	if !morrendo {
	if array_length(checkpointsChecados) > 0 {
		voltarX = array_last(checkpointsChecados).x;
		voltarY = array_last(checkpointsChecados).y - 32;
	} else {
		voltarX = startX;
		voltarY = startY;
	}
	morrendo = true;
	ultimocheckpoint = array_last(checkpointsChecados);
	alarm[5] = (obj_transicao.vel_fade * game_get_speed(gamespeed_fps))/2;
	}
}
#endregion

#region Polimento
// Squash adn Stretch
squash_x = 1;
squash_y = 1;
squash_spd = 0.2; // quão rápido volta ao normal (0 a 1)
// Ledge Assist
ledge_assist = true;
ledge_max_height = 8; // Máximo de pixels que pode subir
// Variable Jump
pulo_held = false;
pulo_tempo = 0;
pulo_tempo_max = 12; // Duração máxima do impulso adicional
pulo_corte = 0.45;   // Multiplicador da velocidade ao soltar
pulo_tempo_min = 5; // Tempo mínimo antes de permitir cortar o pulo
// Look Ahead da câmera
camera_dirX = 0;
camera_dirY = 0;
// Coyote time no wall jump
wall_coyote_max = 8; // duração em frames
wall_coyote_time = 0;
wall_coyote_dir = 0;
// Carregamento do dash
dash_charge = 1;
#endregion

#region Iluminação e Sombra
// Tocha
if !instance_exists(obj_dl_movinglight) {
	torch = instance_create_layer(x,y,"dl_lights",obj_dl_movinglight);
} else {
	torch = instance_find(obj_dl_movinglight, 0);
}
// Estado
torch.estado = 0;
// Direção da mira pelo controle
mira_dir = 0;
mira_gamepad = false;
#endregion
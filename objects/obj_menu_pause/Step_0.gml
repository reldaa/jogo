if instance_exists(obj_camera) {
	menu_x = obj_camera.cam_w / 2;
	menu_y = obj_camera.cam_h / 2;
} else {
	exit;
}
if global.pause == true {
layer_set_visible("bg_pausemenu", true);
#region Preparação

var _botoes;

if (estado == 0) {
    _botoes = botoes_principais;
} else {
    _botoes = botoes_opcoes;
}

var _total = array_length(_botoes);

var _mouse_x = device_mouse_x_to_gui(0);
var _mouse_y = device_mouse_y_to_gui(0);

var _ativar = false;

var _optionLastFrame = selecionado;

#endregion

#region Controle
if (!is_undefined(gamepad_slot) && !gamepad_is_connected(gamepad_slot)) {
    gamepad_slot = undefined;
}

if (is_undefined(gamepad_slot)) {
    var _max_pads = gamepad_get_device_count();
    var _detect_deadzone = max(deadzone + 0.35, 0.5);

    var _axes = [
        gp_axislh, gp_axislv,
        gp_axisrh, gp_axisrv
    ];

    for (var _i = 0; _i < _max_pads; _i++) {
        if (!gamepad_is_connected(_i)) continue;

        var _detected = false;

        var _btn_count = gamepad_button_count(_i);
        for (var _b = 0; _b < _btn_count; _b++) {
            if (gamepad_button_check_pressed(_i, _b)) {
                _detected = true;
                break;
            }
        }

        if (!_detected) {
            for (var _a = 0; _a < array_length(_axes); _a++) {
                var _val = gamepad_axis_value(_i, _axes[_a]);
                if (abs(_val) >= _detect_deadzone) {
                    _detected = true;
                    break;
                }
            }
        }

        if (_detected) {
            gamepad_slot = _i;
            gamepad_set_axis_deadzone(_i, deadzone);
            gamepad_set_button_threshold(_i, 0.2);
            break;
        }
    }
}
#endregion

#region Navegação pelo teclado

if (keyboard_check_pressed(vk_up)) {
    selecionado--;
}

if (keyboard_check_pressed(vk_down)) {
    selecionado++;
}

#endregion

#region Navegação pelo controle
if (!is_undefined(gamepad_slot) && gamepad_is_connected(gamepad_slot)) {
    var _ay = gamepad_axis_value(gamepad_slot, gp_axislv);

    // Debounce / disparo único para o analógico (como check_pressed)
    var _nav_dir = 0;

    if (gamepad_button_check_pressed(gamepad_slot, gp_padu)) _nav_dir = -1;
    if (gamepad_button_check_pressed(gamepad_slot, gp_padd)) _nav_dir =  1;
    if (gamepad_button_check_pressed(gamepad_slot, gp_padd)) _nav_dir =  1;

    if (_nav_dir == 0) {
        if (_ay < -0.6 && _nav_cooldown <= 0) {
            _nav_dir = -1;
            _nav_cooldown = game_get_speed(gamespeed_fps) * .2; // ~220ms entre passos
        } else if (_ay > 0.6 && _nav_cooldown <= 0) {
            _nav_dir = 1;
            _nav_cooldown = game_get_speed(gamespeed_fps) * .2;
        } else if (abs(_ay) < 0.35) {
            _nav_cooldown = 0; // libera rápido ao soltar o analógico
        }
    }

    if (_nav_cooldown > 0) _nav_cooldown--;

    selecionado += _nav_dir;

    confirma_gamepad = gamepad_button_check_pressed(gamepad_slot, gp_face1);
    if (confirma_gamepad) {
        _ativar = true;
    }

    // voltar ao jogo
    if (gamepad_button_check_pressed(gamepad_slot, gp_face2)) {
        global.pause = false;
    }
} else {
    confirma_gamepad = false;
}

selecionado = (((selecionado mod _total) + _total) mod _total);
#endregion

#region Detecção do mouse

for (var i = 0; i < _total; i++) {

    var _y = menu_y + (i - (_total - 1) / 2) * espacamento;

    var _esquerda = menu_x - botao_largura / 2 - botao_area_extra;
    var _direita = menu_x + botao_largura / 2 + botao_area_extra;

    var _topo = _y - botao_altura / 2 - botao_area_extra;
    var _baixo = _y + botao_altura / 2 + botao_area_extra;

    var _sobre = point_in_rectangle(
        _mouse_x,
        _mouse_y,
        _esquerda,
        _topo,
        _direita,
        _baixo
    );

    if (_sobre) {

        // Selecionar botão
        selecionado = i;

        // Clicar
        if (mouse_check_button_pressed(mb_left)) {
            _ativar = true;
        }

    }

}

#endregion

#region Som de selecionar
if _optionLastFrame != selecionado audio_play_sound(sound_switchOption,5,0);
#endregion

#region Ativação pelo teclado

if (keyboard_check_pressed(vk_enter) ||
    keyboard_check_pressed(vk_space)) {

    _ativar = true;

}

#endregion

#region Executar opção

if (_ativar) {
	audio_play_sound(sound_chooseOption,5,0);
    if (estado == 0) {
        switch (selecionado) {
            case 0:
                global.volume += 0.1;

                if (global.volume > 1) {
                    global.volume = 0;
                }

                audio_master_gain(global.volume);
            break;

            case 1:
                tela_cheia = !tela_cheia;
                window_set_fullscreen(tela_cheia);
            break;
			
			case 2:
				global.screenshakeOn = !global.screenshakeOn;
			break;
			
			case 3:
				if audio_is_playing(snd_fase1) audio_stop_sound(snd_fase1) else audio_play_sound(snd_fase1,15,1,.35);
			break;
			
            case 4:
                global.pause = false;
            break;
			
			case 5:
				game_end();
			break;

        }

    }

}

#endregion
#region Voltar

if (estado == 1 && keyboard_check_pressed(vk_escape)) {
    estado = 0;
    selecionado = 0;
}

#endregion

}
else layer_set_visible("bg_pausemenu", false);
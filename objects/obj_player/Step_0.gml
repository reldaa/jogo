#region Preparativos (não mexe nisso aqui se mexer vai quebrar o jogo imbecil adler não mexe
noChaoLastFrame = noChao;
var _bottom_anterior = bbox_bottom;
var _plat_chao = instance_place(x, y + 1, obj_plat_oneway);

var _oneway_chao = (
    _plat_chao != noone
    && bbox_bottom <= _plat_chao.bbox_top + 1
);

noChao = place_meeting(x, y + 1, obj_parede)
      || place_meeting(x, y + 1, obj_plat_movel)
      || _oneway_chao;
#endregion

#region Morrendo

if (morrendo) {
    velh = 0;
    velv = 0;
    empurrao_x = 0;
    empurrao_y = 0;
    dashing = false;
    image_speed = 0;
	
	if obj_transicao.estado == 2 {
		x = voltarX;
		y = voltarY;
		morrendo = false;
	}
	
    exit;
}

if (keyboard_check_pressed(ord("R"))) {
	morte()
}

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

#region Input

_dir = keyboard_check(controles.right[0]) - keyboard_check(controles.left[0]);
camera_dirX = keyboard_check(vk_right) - keyboard_check(vk_left);
camera_dirY = keyboard_check(vk_down) - keyboard_check(vk_up);

if (!is_undefined(gamepad_slot) && gamepad_is_connected(gamepad_slot)) {
    var _ax = gamepad_axis_value(gamepad_slot, gp_axislh);
    var _ay = gamepad_axis_value(gamepad_slot, gp_axislv);

    if (abs(_ax) > deadzone) _dir = _ax;

    if (gamepad_button_check(gamepad_slot, gp_padl)) _dir = -1;
    if (gamepad_button_check(gamepad_slot, gp_padr)) _dir =  1;
}

if (gamepad_slot != undefined && gamepad_is_connected(gamepad_slot)) {
    pulo_gamepad =			gamepad_button_check_pressed(gamepad_slot, controles.up[1]);
    pulo_gamepad_held =		gamepad_button_check(gamepad_slot, controles.up[1]);
	pause_gamepad =			gamepad_button_check_pressed(gamepad_slot, controles.pause[1]);
    correr_gamepad =		gamepad_button_check(gamepad_slot, controles.run[1]);
    dash_gamepad =			gamepad_button_check_pressed(gamepad_slot, controles.dash[1]);
	concentrado_gamepad =	gamepad_button_check(gamepad_slot, controles.estadoConcentrado[1]);
	baixo_gamepad =			gamepad_button_check(gamepad_slot, controles.estadoBaixo[1]);
} else {
    pulo_gamepad =			false;
    pulo_gamepad_held =		false;
    correr_gamepad =		false;
    dash_gamepad =			false;
	pause_gamepad =			false;
	concentrado_gamepad =	false;
	baixo_gamepad =			false;
}

if keyboard_check_pressed(vk_escape) or pause_gamepad {
	global.pause = !global.pause;
}

if global.pause {
	image_speed = 0;
} else {
	image_speed = antigaspeed;
	antigaspeed = image_speed;
}

#region Controle da tocha

var _concentrado_mouse = mouse_check_button(
    controles.estadoConcentrado[0]
);

var _baixo_mouse = mouse_check_button(
    controles.estadoBaixo[0]
);

// Atualizando estado da tocha
if (_concentrado_mouse || concentrado_gamepad) {
    torch.estado = TOCHA.CONCENTRADA;
}
else if (_baixo_mouse || baixo_gamepad) {
    torch.estado = TOCHA.CONTIDA;
}
else {
    torch.estado = TOCHA.NORMAL;
}

// Determinando dispositivo de mira
mira_gamepad = concentrado_gamepad && !_concentrado_mouse;

// Analógico direito
if (!is_undefined(gamepad_slot)
&& gamepad_is_connected(gamepad_slot)) {

    var _ax2 = gamepad_axis_value(gamepad_slot, gp_axisrh);
    var _ay2 = gamepad_axis_value(gamepad_slot, gp_axisrv);

    if (mira_gamepad) {

        // Verificando distância do centro do analógico
        var _magnitude = point_distance(0, 0, _ax2, _ay2);

        if (_magnitude > deadzone) {
            mira_dir = point_direction(
                0, 0,
                _ax2, _ay2
            );
        }

    } else {

        // Look-ahead da câmera
        if (abs(_ax2) > deadzone) camera_dirX = _ax2;
        if (abs(_ay2) > deadzone) camera_dirY = _ay2;

    }
}

#endregion
if global.pause == false {
pulo_held = keyboard_check(controles.up[0]) || pulo_gamepad_held;
tentandoCorrer = keyboard_check(vk_shift) && noChao or (correr_gamepad && noChao);
if (podemexer) {
    if (tentandoCorrer) {
        if (vel < 5) vel += 0.2;
    }
}

if (vel > 3 && !tentandoCorrer) {
    vel -= 0.2;
}

if (wall_jump_timer > 0) {
    // Mantém o impulso do wall jump
} else {
    velh = _dir * vel;
}

if ((keyboard_check_pressed(controles.dash[0]) || dash_gamepad) && canDash && podemexer) {
    var _dash_dir = sign(_dir);
    if (_dash_dir == 0) _dash_dir = (escalax != 0) ? sign(escalax) : 1;

    dashing = true;
    dash_timer = dash_duracao;
    dash_dir = _dash_dir;
    canDash = false;
}

if (dashing) {
    dash_timer--;
    velh = dash_dir * dash_vel;
    velv = 0; // opcional: tira gravidade durante o dash

    if (dash_timer <= 0) {
        dashing = false;
        velh = dash_dir * vel; // ou 0 para frear seco
    }
} else {
    if (wall_jump_timer > 0) {
    // Mantém o impulso do wall jump
} else {
    velh = _dir * vel;
	if noChao and !canDash {
		canDash = true;
	}
}
}

if (wall_jump_timer > 0) {
    wall_jump_timer--;
}

if (keyboard_check_pressed(controles.up[0]) or pulo_gamepad) {
    buffer_time = buffer_max;
} else {
    buffer_time = max(0, buffer_time - 1);
}

#endregion

#region Movimentação Horizontal

if (podemexer) {
    var _move_h = velh;
    var _step_h = sign(_move_h);

    if (!place_meeting(x + _move_h, y, obj_parede)) {
    x += _move_h;
	
	//toca som do passo no alarm pra nao ficar spamando
    if (velh != 0 && noChao) {
	    if (alarm[0] <= 0) {
	        audio_play_sound(snd_footstep, 6, false);
	        alarm[0] = 0.28 * game_get_speed(gamespeed_fps);
	    }
	} else {
	    alarm[0] = -1;
	}

} else {

    var _ledge_encontrado = false;

    // Tenta encontrar uma posição ligeiramente mais alta
    var _frente = instance_place(x + _move_h, y, obj_plat_movel);
    var _contra = _frente != noone && _frente.dy == 0 && _frente.dx * _move_h < 0;
    if (!_contra && ledge_assist && !noChao && !dashing && velv >= 0) {

        for (var _i = 1; _i <= ledge_max_height; _i++) {

            // Verifica se subir permite atravessar horizontalmente
            if (!place_meeting(x, y - _i, obj_parede)
            && !place_meeting(x + _move_h, y - _i, obj_parede)) {

                y -= _i;
                x += _move_h;

                velv = 0;
                _ledge_encontrado = true;
				show_debug_message("achou ledge to subindo")

                break;
            }
        }
    }

    // Se não conseguiu subir, resolve a colisão normalmente
    if (!_ledge_encontrado) {

        while (!place_meeting(x + _step_h, y, obj_parede) && _step_h != 0) {
            x += _step_h;
        }

        velh = 0;
    }
}

    var _plat_col = instance_place(x, y, obj_plat_movel);
    if (_plat_col != noone) {
        if (bbox_bottom <= _plat_col.bbox_top + abs(_plat_col.dy) + 6 && velv >= 0) {
            var _alvo_y = _plat_col.bbox_top - (bbox_bottom - y);
            if (!place_meeting(x, _alvo_y, obj_parede)) {
                y = _alvo_y;
                noChao = true;
                velv = 0;
            }
        } else {
            var _vel_rel = velh - _plat_col.dx;
            var _dir_saida = (_vel_rel != 0) ? -sign(_vel_rel) : sign(_plat_col.dx);
            if (_dir_saida == 0) _dir_saida = -1;

            var _limite = 16;
            while (place_meeting(x, y, _plat_col) && _limite > 0) {
                if (!place_meeting(x + _dir_saida, y, obj_parede)) {
                    x += _dir_saida;
                } else {
                    break;
                }
                _limite--;
            }
            velh = 0;
        }
    }
}

#endregion

#region Física

wall_dir = 0;
naParede = false;

if (!noChao && !dashing && !wall_jumping) {

    if (place_meeting(x - 1, y, obj_parede)) {
        wall_dir = -1;
    }
    else if (place_meeting(x + 1, y, obj_parede)) {
        wall_dir = 1;
    }

    // Só considera wall slide enquanto estiver caindo
    if (wall_dir != 0 && velv >= 0) {
        naParede = true;
    }
}

// Wall Coyote Time
if (wall_dir != 0 && !noChao && !dashing) {
    wall_coyote_time = wall_coyote_max;
    wall_coyote_dir = wall_dir;
} else {
    wall_coyote_time = max(0, wall_coyote_time - 1);
}

if (noChao) {
    coyote_time = coyote_max;
    podepular = true;
    deusegundopulo = false;
} else {
    coyote_time = max(0, coyote_time - 1);
}

if (buffer_time > 0) {

    // Pulo normal
    if (podepular && coyote_time > 0) {

        velv = -pulo_forca;

        podepular = false;
        coyote_time = 0;
        buffer_time = 0;

        pulo_tempo = pulo_tempo_max;

        audio_play_sound(snd_jump,5,0,0.2);
        squash_x = 0.75;
        squash_y = 1.3;

    }

    // Wall Jump com Coyote Time
	else if (wall_jump_enabled && wall_coyote_time > 0 && !noChao) {

	    velv = -wall_jump_v;
	    velh = -wall_coyote_dir * wall_jump_h;

	    wall_jumping = true;

	    wall_jump_timer = wall_jump_lock;
	    wall_coyote_time = 0;
	    buffer_time = 0;

	    pulo_tempo = 0;

	    audio_play_sound(snd_jump, 5, 0, 0.2);
	    squash_x = 0.75;
	    squash_y = 1.3;
	}

    // Pulo duplo
    else if (!deusegundopulo && !podepular && !noChao) {

        velv = -pulo_forca;

        deusegundopulo = true;
        buffer_time = 0;

        pulo_tempo = pulo_tempo_max;

        audio_play_sound(snd_jump,5,0,0.2);
        squash_x = 0.75;
        squash_y = 1.3;
    }
}
// Variable Jump
if (!wall_jumping && velv < 0 && pulo_tempo > 0) {

    if (pulo_held) {
        pulo_tempo--;
    } else if (pulo_tempo <= pulo_tempo_max - pulo_tempo_min) {
        velv *= pulo_corte;
        pulo_tempo = 0;
    } else {
        pulo_tempo--;
    }

} else {
    pulo_tempo = 0;
}

// Gravidade
if (!noChao) {
    velv = min(velv + grav, velv_max);
}

if (naParede) {

    // Acelera progressivamente a descida
    wall_slide_vel = min(
        wall_slide_vel + wall_slide_accel,
        wall_slide_max
    );

    // Limita a velocidade de queda
    velv = min(velv, wall_slide_vel);

} else {
    // Reseta a velocidade ao sair da parede
    wall_slide_vel = 0;
}

if (noChao) {
    if (!dashing && alarm[1] <= 0) canDash = true;
}

if (velv >= 0) {
    wall_jumping = false;
}

#endregion

#region Movimentação Vertical

if (podemexer) {
    var _move_v = velv;
    var _step_v = sign(_move_v);
    var _velv_anterior = velv;

    if (!place_meeting(x, y + _move_v, obj_parede)) {
        y += _move_v;
		} else {
        while (!place_meeting(x, y + _step_v, obj_parede) && _step_v != 0) {
            y += _step_v;
        }
        if (_velv_anterior > 0) {
            noChao = true;
        }
        velv = 0;
    }
}

#endregion

#region Plataforma One-Way
// Colisão com plataformas one-way
if (velv >= 0) {
    var _plat = collision_rectangle(
        bbox_left,
        bbox_bottom - max(1, velv),
        bbox_right,
        bbox_bottom,
        obj_plat_oneway,
        false,
        true
    );

    if (_plat != noone) {
        if (_bottom_anterior <= _plat.bbox_top + 1) {
            y -= bbox_bottom - _plat.bbox_top;
            velv = 0;
            noChao = true;
        }
    }
}
#endregion

#region Plataforma Móvel

var _plat = instance_place(x, y + 1, obj_plat_movel);

if (_plat == noone) {
    _plat = instance_place(x, y + 4, obj_plat_movel);
    if (_plat != noone && velv < 0) _plat = noone;
}

if (_plat != noone && bbox_bottom > _plat.bbox_top + 6) {
    _plat = noone;
}

if (_plat != noone && podemexer) {
    if (_plat.dx != 0) {
        var _pdx = _plat.dx;
        var _pstep_x = sign(_pdx);
        if (!place_meeting(x + _pdx, y, obj_parede)) {
            x += _pdx;
        } else {
            while (!place_meeting(x + _pstep_x, y, obj_parede) && _pstep_x != 0) {
                x += _pstep_x;
            }
        }
    } 

    if (_plat.dy > 0) {
        var _pdy_down = _plat.dy+1;
        var _pstep_y_down = sign(_pdy_down);
        if (!place_meeting(x, y + _pdy_down, obj_parede)) {
            y += _pdy_down;
        } else {
            while (!place_meeting(x, y + _pstep_y_down, obj_parede) && _pstep_y_down != 0) {
                y += _pstep_y_down;
            }
        }
        
        noChao = true;
		show_debug_message("estou em uma plataforma e nochao foi setado pra true")
    } else if (_plat.dy < 0) {
        var _pdy_up = _plat.dy;
        var _pstep_y_up = sign(_pdy_up);
        if (!place_meeting(x, y + _pdy_up, obj_parede)) {
            y += _pdy_up;
        } else {
            while (!place_meeting(x, y + _pstep_y_up, obj_parede) && _pstep_y_up != 0) {
                y += _pstep_y_up;
            }
        }
        noChao = true;
    }
	if (_plat.dy != 0) {
	    noChao = true;
	    podepular = true;
	    coyote_time = coyote_max;
	}
}

#endregion

#region Sprite

if (sign(velh) != 0) {
    escalax = sign(velh);
}

if dashing {
	sprite_index = spr_player_dash;
} else if (naParede) {
    sprite_index = spr_player_wall;
	if wall_dir > 0 and wall_dir < 180 {
		escalax = 1;
	} else escalax = -1;
} else if (!noChao) {
    if (velv >= 0) {
        sprite_index = spr_vitor_fall;
    } else {
        sprite_index = spr_vitor_jump;
    }
} else if (velh != 0) {
    if (vel <= 3) {
        sprite_index = spr_vitor_walk;
    } else {
        sprite_index = spr_vitor_run;
    }
} else {
    sprite_index = spr_vitor_idle;
}

#endregion

#region Empurrão

// cancela o empurrão enquanto volta para o início
if (voltando) empurrao_x = 0;

if (empurrao_x != 0) {
    var _dir_emp = sign(empurrao_x);
    var _resto = abs(empurrao_x);

    // anda de 1 em 1 pixel para não atravessar parede
    while (_resto > 0) {
        var _passo = min(1, _resto);
        if (bate_parede(x + _dir_emp * _passo, y)) {
            empurrao_x = 0;
            break;
        }
        x += _dir_emp * _passo;
        _resto -= _passo;
    }

    empurrao_x *= 0.8; // atrito
    if (abs(empurrao_x) < 0.1) empurrao_x = 0;
}

if (voltando) empurrao_x = 0;

if (empurrao_y != 0) {
    var _dir_emp = sign(empurrao_y);
    var _resto = abs(empurrao_y);

    // anda de 1 em 1 pixel para não atravessar parede
    while (_resto > 0) {
        var _passo = min(1, _resto);
        if (bate_parede(x, y + _dir_emp * _passo)) {
            empurrao_y = 0;
            break;
        }
        y += _dir_emp * _passo;
        _resto -= _passo;
    }

    empurrao_y *= 0.8; // atrito
    if (abs(empurrao_y) < 0.1) empurrao_y = 0;
}

#endregion

#region Polimento
if noChaoLastFrame != noChao and noChao {
	audio_play_sound(snd_land,5,0, 0.2);
	squash_x = 1.35;
	squash_y = 0.68;
}

squash_x = lerp(squash_x, 1, squash_spd);
squash_y = lerp(squash_y, 1, squash_spd);

#region carregador visual do dash
if (canDash) {
    dash_charge = 1;
} else {
    dash_charge = 1 - (alarm[1] / dashCooldown);
}

dash_charge = clamp(dash_charge, 0, 1);
#endregion

// luz

#endregion

}
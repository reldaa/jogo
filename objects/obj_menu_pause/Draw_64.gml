if global.pause {
#region Configurações

draw_set_halign(fa_center);
draw_set_valign(fa_center);

#endregion

#region Selecionar menu

var _botoes;

if (estado == 0) {
    _botoes = botoes_principais;
} else {
    _botoes = botoes_opcoes;
}

#endregion

#region Título

draw_set_font(fonte_menu_titulo);
draw_set_color(c_white);

if (estado == 0) {
    // draw_text(menu_x, menu_y - 160, "PAUSADO");
}

#endregion

#region Botões

draw_set_font(fonte_menu_botao);
var _total = array_length(_botoes);

for (var i = 0; i < _total; i++) {

    var _y = menu_y + (i - (_total - 1) / 2) * espacamento;

    var _selecionado = (i == selecionado);

    // Cor do botão
    var _cor = botao_cor_normal;

    if (_selecionado) {
        _cor = botao_cor_selecionado;
		// Desenhar sprite com Nine Slice
	    draw_sprite_stretched_ext(
	        sprite_botao,
	        0,
	        menu_x - botao_largura / 2,
	        _y - botao_altura /2,
	        botao_largura,
	        botao_altura,
	        _cor,
	        1
	    );
    }

    // Escala do texto
    var _escala = escala_normal;

    if (_selecionado) {
        _escala = escala_selecionado;
    }

    // Texto
    var _texto = _botoes[i];

    // Informações do submenu
    if (estado == 0) {

        switch (i) {

            case 0:
                _texto += ": " + string(round(global.volume * 100)) + "%";
            break;

            case 1:
                _texto += ": " + (tela_cheia ? "On" : "Off");
            break;
			
            case 2:
                _texto += ": " + (global.screenshakeOn ? "On" : "Off");
            break;
            case 3:
                _texto += ": " + (audio_is_playing(snd_fase1) ? "On" : "Off");
            break;

        }

    }

    draw_set_color(c_white);

    if !_selecionado draw_text_ext_transformed_colour(
        menu_x,
        _y,
        _texto,
		12,
		99999,
        _escala -.2,
        _escala -.2,
        0,
		c_gray, c_gray,c_gray,c_gray,.8
    ) else draw_text_ext_transformed_colour(
        menu_x,
        _y,
        _texto,
		12,
		99999,
        _escala -.2,
        _escala -.2,
        0,
		c_white, c_white,c_white,c_white,1
		)
}
draw_set_font(-1);

#endregion

#region Restaurar configurações

draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(-1);

#endregion
}
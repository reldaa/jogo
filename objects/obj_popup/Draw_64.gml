// Configurações da viewport
var viewport = room_get_viewport(room, 0);
var viewportWidth = 854;
var viewportHeight = 480;

// Configurações do texto
draw_set_font(fnt_bolachasfaltando);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_alpha(alpha);
draw_set_colour(color_text);

// Desenhando texto na tela
draw_text(viewportWidth/2, viewportHeight/3, text);
draw_text_transformed(viewportWidth/2, viewportHeight/3 + 30, text2, .4,.4,0);

// Resetando tudo
draw_set_alpha(1);
draw_set_font(-1);
draw_set_halign(-1);
draw_set_colour(-1);
draw_set_valign(-1);

// Dimensões do texto
var largura_texto = string_width(text);
var altura_texto = string_height(text);

// Configurações
var centro_x = viewportWidth / 2;
var y_texto = viewportHeight / 3;
var margem = 38;       // Espaço entre texto e divider
var largura_divider = 186;
var altura_divider = 27;

// Escalas do sprite
var escala_x = largura_divider / sprite_get_width(divider);
var escala_y = altura_divider / sprite_get_height(divider);

// Posição vertical centralizada com o texto
var pos_y = y_texto + altura_texto / 2 - 4 * escala_x ;

// Divider esquerdo
draw_sprite_ext(
    divider, 0,
    centro_x - largura_texto/2 - margem - largura_divider/2 - 10,
    pos_y,
    -escala_x, escala_y,
    0, color_divider, alpha
);

// Divider direito
draw_sprite_ext(
    divider, 0,
    centro_x + largura_texto/2 + margem + largura_divider/2,
    pos_y,
    escala_x, escala_y,
    0, color_divider, alpha
);
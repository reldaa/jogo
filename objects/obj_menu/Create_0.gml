#region Configurações gerais

// Estado do menu
estado = 0;

// Navegação
selecionado = 0;

// Espaçamento entre os botões
espacamento = 60;

// Posição do menu
menu_x = display_get_gui_width() / 2;
menu_y = display_get_gui_height() / 2;

// Fonte
fonte_menu = -1;

// Cores
cor_normal = c_white;
cor_selecionado = c_yellow;
cor_fundo = c_black;

// Escala dos textos
escala_normal = 1;
escala_selecionado = 1.2;

// Alinhamento
alinhamento = fa_center;

// Animação
animacao = true;

#endregion

#region Menu principal

botoes_principais = [
    "Play",
    "Options",
    "Credits",
    "Exit"
];

#endregion

#region Menu de opções

botoes_opcoes = [
    "Volume",
    "Fullscreen",
	"Screenshake",
    "Go Back"
];

// Configurações
volume = 1;
tela_cheia = window_get_fullscreen();

#endregion

#region Aparência dos botões

// Fonts
fonte_menu_titulo = fnt_menuTitulo;
fonte_menu_botao = fnt_menuBotao;

// Sprite de fundo
sprite_botao = spr_menu_botao2;

// Dimensões
botao_largura = 300;
botao_altura = 72;

// Cores
botao_cor_normal = c_gray;
botao_cor_selecionado = c_white;

// Transparência
botao_alpha = 1;

// Espaçamento
espacamento = 70;

// Área de interação
botao_area_extra = 0;

#endregion

#region Configurações de jogo
global.screenshakeOn = true;
global.idioma = 0;
global.volume = 100;
#endregion

#region Sons
sound_switchOption = snd_switchoption;
sound_chooseOption = snd_chooseoption;
#endregion

#region Gamepad
gamepad_slot = undefined;
deadzone = 0.25;
_nav_cooldown = 0;
#endregion
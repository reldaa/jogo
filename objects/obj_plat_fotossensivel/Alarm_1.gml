// Verifica se o jogador ainda está dentro da plataforma
var _player = scr_dl_iluminado(x,y,0.04,occluder);

if (_player) {
    // Ainda tem alguém dentro: tenta novamente em alguns frames
    alarm[1] = 5;
} else {
    // Pode reaparecer normalmente
    estado = 0;

    mask_index = mascara_original;
    visible = true;

    tempo_tremor = 0;
    angle = 0;
	scr_dl_occluser();
}
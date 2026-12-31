// Detecta se o jogador está sobre a plataforma
iluminado = scr_dl_iluminado(x, y,0.04, occluder);

// Começa a contagem quando o jogador pisa
if (estado == 0 && iluminado) {
    estado = 1;
    alarm[0] = tempo_sumir * room_speed;
}

// Efeito visual de tremor
if (estado == 1) {
    tempo_tremor++;

    angle = sin(tempo_tremor * 1.5) * 2;
} else {
    angle = 0;
}
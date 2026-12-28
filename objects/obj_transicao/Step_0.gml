// Detecta a morte do jogador
if (estado == 0) {
    if (instance_exists(obj_player)) {
        if (obj_player.morrendo) or transiciona {
            estado = 1;
			transiciona = false;
        }
    }
}

// Fade-in: escurecendo
if (estado == 1) {
    alpha += vel_fade;

    if (alpha >= 1) {
        alpha = 1;
        estado = 2;
    }
}

// Fade-out: clareando
if (estado == 2) {
    alpha -= vel_fade;

    if (alpha <= 0) {
        alpha = 0;
        estado = 0;
    }
}
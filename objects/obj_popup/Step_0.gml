var dt = 1 / game_get_speed(gamespeed_fps);

switch (estado) {
    // Fade in
    case 0:
        timer += dt;
        alpha = clamp(timer / tempo_fade, 0, 1);

        if (timer >= tempo_fade) {
            estado = 1;
            timer = 0;
        }
    break;

    // Permanência na tela
    case 1:
        timer += dt;
        alpha = 1;

        if (timer >= temponatela) {
            estado = 2;
            timer = 0;
        }
    break;

    // Fade out
    case 2:
        timer += dt;
        alpha = 1 - clamp(timer / tempo_fade, 0, 1);

        if (timer >= tempo_fade) {
            instance_destroy();
        }
    break;
}
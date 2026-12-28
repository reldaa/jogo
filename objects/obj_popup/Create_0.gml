// Configurações
alpha = 0;
tempo_fade = 0.5;  // Duração de cada transição

// Estados
estado = 0; // 0 = Fade in, 1 = Espera, 2 = Fade out

// Inicializando animação
timer = 0;

obj_transicao.alpha = 1;
obj_transicao.estado = 2;
//6obj_transicao.transiciona = true;
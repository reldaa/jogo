if (estado == 1) {
    estado = 2;

    // Desativa a colisão
    mask_index = spr_mask_vazia;

    // Esconde a plataforma
    visible = false;
	
	// Para de fazer sombra
	instance_destroy(occluder);

    // Agenda o reaparecimento
    alarm[1] = tempo_reaparecer * room_speed;
}
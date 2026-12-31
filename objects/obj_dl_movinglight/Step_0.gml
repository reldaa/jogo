// Herdando da luz padrão
event_inherited();

// Posição da luz
estados[1].dir = point_direction(x,y,mouse_x,mouse_y);
if mouse_x > obj_player.x and estado == 1 { // Mouse à direita do player
	// Ficando com o player
	if !obj_player.naParede {
		x = obj_player.x + 18 * obj_player.escalax;
	} else {
		x = obj_player.x + 18 * -obj_player.escalax;
	}
} else {
	// Ficando com o player
	if !obj_player.naParede {
		x = obj_player.x - 18 * obj_player.escalax;
	} else {
		x = obj_player.x + 18 * -obj_player.escalax;
	}
}
y = obj_player.y - 10;

// Mantendo o estado
size	= estados[estado].size;
dir		= estados[estado].dir;
str		= estados[estado].str;
fov		= estados[estado].fov;

// Atualizando o estado
if mouse_check_button_pressed(mb_left) {
	estado += 1;
}
if estado >= array_length(estados) {
	estado = 0;
}
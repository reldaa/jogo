// Definindo estado
if !variable_instance_exists(self, "estado") {
	estado = 0;
}

// Direção da luz pro mouse
mouse_dir = point_direction(x,y,mouse_x,mouse_y);

// Configurações dos estados
estados = [
	// Estado 0 (Normal)
	{size: 768, str: -.8, dir: 0, fov: 360},
	// Estado 1 (Concentrada/Lanterna)
	{size: 1024, str: -1, dir: mouse_dir, fov: 60},
	// Estado 2 (Contida)
	{size: 512, str: -.4, dir: 0, fov: 360}
]
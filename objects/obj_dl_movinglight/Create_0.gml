// Definindo estado
if !variable_instance_exists(self, "estado") {
	estado = 0;
}

// Direção da luz pro mouse
mouse_dir = point_direction(x,y,mouse_x,mouse_y);

// Enumerando os estados
enum TOCHA {
    NORMAL,
    CONCENTRADA,
    CONTIDA
}

// Configurações dos estados
estados = [
    {size: 768,  str: -0.8, dir: 0, fov: 360},
    {size: 4096, str: 0.5,  dir: 0, fov: 45},
    {size: 64,   str: -1,   dir: 0, fov: 360}
];
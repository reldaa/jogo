/*
// Evento Draw da plataforma móvel
var _tile_tamanho = 32; // Largura/altura do seu tile em pixels
var _qtd_blocos = round(image_xscale);

// Índices do seu Tile Set (substitua pelos números do seu tileset)
var _tile_esq = 46;
var _tile_meio = 47;
var _tile_dir = 48;

for (var i = 0; i < _qtd_blocos; i++) {
    var _draw_x = x + (i * _tile_tamanho);
    var _tile_atual = _tile_meio;
    
    // Define as pontas se a plataforma tiver mais de 1 bloco
    if (i == 0) {
        _tile_atual = _tile_esq;
    } else if (i == _qtd_blocos - 1) {
        _tile_atual = _tile_dir;
    }
    
    // Desenha o tile na posição atual da plataforma
    draw_tile(tls_terrain, _tile_atual, 0, _draw_x -32, y-16);
}

*/
draw_self();
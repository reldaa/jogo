// O Begin Step já resolve o contato horizontal.
if (other.dy == 0) exit;

if (other.dx != 0) and noChao {
    var _distancia = (16 * abs(other.image_xscale)) * vel;
    var _forca = max(_distancia * 0.2, abs(other.dx) + 1);
    empurrao_x = sign(other.dx) * _forca;
    empurrao_plat = other.id;
}

if (other.dy != 0) and noChao {
    var _distancia = (16 * abs(other.image_yscale)) * vel;
    var _forca = max(_distancia * 0.2, abs(other.dy) + 1);
    empurrao_y = sign(other.dy) * _forca;
    empurrao_plat = other.id;
}
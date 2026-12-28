if !instance_exists(obj_checkpoint) instance_destroy();

_instancias = [];

with (obj_checkpoint) {
    array_push(obj_checkpointHandler._instancias, id);
}

array_sort(_instancias, function(_a, _b) {
    return _a.x - _b.x;
});

var _total = array_length(_instancias);

for (var _i = 0; _i < _total; _i++) {
    var _inst = _instancias[_i];
    _inst.ordem = _i + 1; 
}

for (var i=0; i < array_length(_instancias); i++) {
	show_debug_message("Checkpoint " + string(i) + " | X: " + string(_instancias[i].x));
}
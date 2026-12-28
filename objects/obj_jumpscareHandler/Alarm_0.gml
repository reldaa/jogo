var jumpscare = jumpscares[irandom(array_length(jumpscares)-1)]
var jumpscareObj = instance_create_layer(obj_player.x,obj_player.y,"jumpscare",obj_jumpscare);
jumpscareObj.spr = jumpscare;

tempo = irandom_range(25, 80)
timeleft = tempo * game_get_speed(gamespeed_fps);
alarm[0] = timeleft;
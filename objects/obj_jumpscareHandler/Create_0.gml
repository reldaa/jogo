randomize();
jumpscares = [
	jumpscare1,
	jumpscare2
]
tempo = irandom_range(30, 60)
timeleft = tempo * game_get_speed(gamespeed_fps);
alarm[0] = timeleft;
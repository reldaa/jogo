if !global.pause {
if global.bolachas >= bolachatotal {
	global.bolachas += 15;
	audio_play_sound(snd_bolacha,10,0);
	show_message("passou de fase parabens")
	room_goto_next();
	instance_destroy();
}}
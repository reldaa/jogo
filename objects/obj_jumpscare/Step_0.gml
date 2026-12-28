tempo--;

if (tempo <= 0) {
    instance_destroy();
	audio_stop_sound(snd);
}

if !global.pause {
global.bolachas += 1;
audio_play_sound(snd_bolacha,10,0,0.4);
instance_destroy();
}
snd = snd_jumpscare;

tempo = game_get_speed(gamespeed_fps) * 0.8; // duração em frames (ajuste ao gosto)
tremor = 12;              // intensidade do shake em pixels
tocar_uma_vez = true;

audio_sound_gain(snd, 300);
audio_play_sound(snd, 10, false);
audio_sound_gain(snd, 100);
draw_self();
draw_set_halign(fa_center);
draw_set_font(fnt_bolachasfaltando);
font_enable_effects(fnt_bolachasfaltando, true, {
    outlineEnable:		true,
    outlineDistance:	16,
    outlineColour:		c_black,
	outlineAlpha:		1
});

draw_text(x, y - sprite_height / 2 - 32, string(global.bolachas) + " / " + string(bolachatotal));

#region Resetando parâmetros
draw_set_halign(-1);
draw_set_font(-1);
#endregion
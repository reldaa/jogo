function scr_dl_occluser(){
	occluder = instance_create_layer(x,y,"occluders",obj_dl_occluder);
	occluder.image_xscale = image_xscale*16;
	occluder.image_yscale = image_yscale*16;
	
	occluder.visible = true;
}
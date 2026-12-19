switch(ready_state){

	case "fade_in":
		image_alpha = min(1, image_alpha + fade_in_spd);
		if(image_alpha >= 1) ready_state = "hold";
		break;

	case "hold":
		ready_timer++;
		if(ready_timer >= ready_time) ready_state = "fade_out";
		break;

	case "fade_out":
		image_alpha -= fade_out_spd;
		if(image_alpha <= 0){
			instance_create_layer(spawn_x, spawn_y, layer, global.char_intro);
			instance_destroy();
		}
		break;
}
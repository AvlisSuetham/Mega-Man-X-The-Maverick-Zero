switch(intro_state){

	// ===== CAINDO COMO PILAR DE LUZ =====
	case "fall":
		fall_timer++;
		image_index = (fall_timer div 2) mod 2;   // alterna frames 0 e 1

		var landed = false;
		repeat(fall_spd){
			if(place_meeting(x,y+1,obj_intro_point)){
				landed = true;
				break;
			}
			y += 1;
		}

		if(landed){
			intro_state = "anim";
			anim_frame = 2;
			anim_timer = intro_time[anim_frame];
			image_index = anim_frame;
		}
		break;

	// ===== ANIMAÇÃO DA INTRO =====
	case "anim":
		image_index = anim_frame;
		anim_timer--;

		if(anim_timer <= 0){
			anim_frame++;
			if(anim_frame >= image_number){
				global.player_on = true;
				instance_destroy();
			}else{
				anim_timer = intro_time[anim_frame];
			}
		}
		break;
}
vspd = move_dir * move_spd;

if(instance_place(x,y+sign(vspd),obj_wall)){
	move_dir*=-1;	
}

var c = place_meeting(x,y + 1,obj_player_zero) or place_meeting(x,y-1,obj_player_zero);

if(c){
	with(obj_player_zero){
		y+=other.vspd;
	}
}

y+=vspd;
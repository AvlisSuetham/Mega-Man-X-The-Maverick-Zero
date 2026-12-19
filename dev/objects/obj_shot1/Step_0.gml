x += hspd;

if(place_meeting(x,y,obj_wall)){
	instance_destroy();
	exit;
}

var target = instance_place(x,y,obj_enemy_parent);
if(target){
	instance_destroy(target);
	if(!pierce){
		instance_destroy();
		exit;
	}
}

// saiu da tela
if(x < camera_get_view_x(view_camera[0]) - 32
or x > camera_get_view_x(view_camera[0]) + camera_get_view_width(view_camera[0]) + 32){
	instance_destroy();
}
x += hspd;

if(place_meeting(x,y,obj_wall)){
	instance_destroy();
	exit;
}

var hits = ds_list_create();
instance_place_list(x, y, obj_enemy_parent, hits, false);
for(var i = 0; i < ds_list_size(hits); i++){
	var target = hits[| i];
	if(!array_contains(hit_list, target)){
		array_push(hit_list, target);
		enemy_take_damage(target, damage);
		if(!pierce){
			ds_list_destroy(hits);
			instance_destroy();
			exit;
		}
	}
}
ds_list_destroy(hits);

// saiu da tela
if(x < camera_get_view_x(view_camera[0]) - 32
or x > camera_get_view_x(view_camera[0]) + camera_get_view_width(view_camera[0]) + 32){
	instance_destroy();
}
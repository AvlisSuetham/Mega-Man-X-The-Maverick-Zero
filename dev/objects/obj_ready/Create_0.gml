char_get();
alarm[0] = 10;
sprite_index = spr_ready;
image_speed = 0.25;          // 4 steps por frame (pisca entre as 3 versões)
image_alpha = 0;             // começa invisível

ready_state = "fade_in";     // "fade_in" -> "hold" -> "fade_out"
fade_in_spd = 0.04;
fade_out_spd = 0.05;
ready_time = 90;             // steps com o texto 100% visível
ready_timer = 0;

// onde o Zero nasce (acima da tela, centro da câmera)
spawn_x = camera_get_view_x(view_camera[0]) + camera_get_view_width(view_camera[0]) / 2;
spawn_y = camera_get_view_y(view_camera[0]) - 8;
audio_play_sound(snd_intro,1,false);
sprite_index = spr_zero_intro;
image_speed = 0;
image_index = 0;
y = obj_player_zero.y - 150;
x = obj_player_zero.x;
intro_state = "fall";      // "fall" -> "anim"
fall_spd = 8;              // pixels por step (inteiro)
fall_timer = 0;

// duração (em steps) de cada frame da animação; 0 e 1 são o pilar caindo
intro_time = [
	0, 0,          // 0-1  pilar de luz (loop enquanto cai)
	4,             // 2    chama fina
	4,             // 3    orbe pequeno
	3, 3, 3, 3,    // 4-7  orbes grandes
	3, 3, 3,       // 8-10 silhueta branca
	5, 4, 4, 4, 4, // 11-15 Zero se formando
	12             // 16   pose final (segura um pouco antes de entregar)
];
anim_frame = 2;
anim_timer = 0;
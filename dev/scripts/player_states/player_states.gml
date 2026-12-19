// ============================================================
//  INICIALIZAÇÃO DAS VARIÁVEIS NOVAS
//  Chamar no FINAL do Create do obj_player: player_init_new_moves();
// ============================================================
function player_init(){

	// ============================================================
	//  MOVIMENTO
	// ============================================================
	x_scale = 1;
	can_move = 0;
	move_spd = 0;
	move_spd_max = 3.0;
	acc = 0.3;
	dcc = 0.3;

	prewalk = false;
	prewalk_done = false;
	prewalk_time = 0;
	prewalk_time_max = 2;

	// ============================================================
	//  PULO / AR
	// ============================================================
	jump = false;
	jump_max = 2;
	jump_count = jump_max;
	jump_height = 7;
	coyote_time_max = 10;
	coyote_time = 0;

	air_anim = false;        // true enquanto a animação de ar estiver rodando
	was_ground = true;       // estava no chão no frame anterior?
	land_timer = 0;
	land_time = 8;           // duração do pouso em frames (2 quadros de 4)

	jump_rise_end = 4;       // último quadro da subida (fica preso nele)
	jump_fall_start = 5;     // primeiro quadro do apex/queda
	jump_rise_spd = 0.5;     // velocidade da subida (quadros por frame)
	jump_fall_spd = 0.4;     // velocidade da queda
	jump_last = sprite_get_number(spr_zero_jump) - 1; // quadro final, onde a animação fica presa

	// ============================================================
	//  PAREDE
	// ============================================================
	wall_phase      = 0;     // 0 = fora da parede, 1 = cling (anim), 2 = slide (loop)
	wall_anim       = 0;
	wall_cling_spd  = 0.4;   // velocidade da animação de cling
	wall_kick_spd   = 4;     // impulso horizontal do wall kick
	wall_kick_time  = 12;    // duração (frames) da animação de wall kick
	wall_kick_timer = 0;

	// ============================================================
	//  AGACHAR
	// ============================================================
	crouch_idx      = 0;
	crouch_spd      = 0.5;

	// ============================================================
	//  ESCADA
	// ============================================================
	ladder_phase      = 0;     // 0 = subindo/descendo, 1 = passando pelo topo (sobe), 2 = saindo pelo topo (desce)
	ladder_idx        = 0;
	ladder_spd        = 2;     // pixels por frame (use inteiro)
	ladder_anim_spd   = 0.2;
	ladder_loop_start = 1;     // frame 0 = agarrar, 1..10 = loop
	ladder_cooldown   = 0;

	ladder_top_idx    = 0;
	ladder_top_spd    = 0.25;
	ladder_top_h      = 24;    // quantos pixels ele sobe/desce na animação do topo (ajuste)
	ladder_top_y0     = 0;

	// ============================================================
	//  DASH
	// ============================================================
	dash = true;
	dash_delay = 30;
	dash_force = 5;
	dash_time = 0;
	dash_distance = 25;
	dash_dir = 0;           // 0 = direita, 180 = esquerda
	dash_air = false;       // dash começou no ar?
	dash_jump = false;      // pulou durante o dash (mantém a velocidade)
	dash_time_min = 10;     // soltar o botão antes disso não corta o dash
	dash_start_time = 6;    // frames da animação de arranque
	dash_end_time = 8;      // frames da freada
	dash_end_timer = 0;

	air_dash_max = 1;                  // quantos dashes aéreos pode dar antes de tocar o chão
	air_dash_count = air_dash_max;     // dashes aéreos que ainda restam (recarrega no chão)

	// rastro do dash
	trail = [];
	trail_timer = 0;
	trail_interval = 2;     // cria uma imagem a cada 2 frames
	trail_alpha = 0.6;
	trail_fade = 0.05;

	// ============================================================
	//  DANO
	// ============================================================
	damage_dir = 0;
	damage_recoil = 4;
	damage_time = 0;
	damage_distance = 18;

	// ============================================================
	//  ESPADA
	// ============================================================
	slash_type   = "";      // "a","a_end","b","c","air","land","crouch","wall"
	slash_buffer = false;   // D apertado durante o combo
	slash_speed  = 1;       // velocidade da animação (ajuste se ficar rápido)

	// ---- sword cancel ----
	// segurando o dash (A) e apertando a espada (D): spam de slash_a acelerado
	sword_cancel       = true;   // liga/desliga o sword cancel
	sword_cancel_speed = 1.5;    // image_speed dos golpes enquanto o A estiver segurado
	sword_buffer       = false;  // D apertado, esperando o frame de cancelar

	// ============================================================
	//  BUSTER
	// ============================================================

	// ---- tiro ----
	shoot_timer = 0;
	shoot_time = 14;        // duração da pose de tiro, em frames
	shot_speed = 8;
	shot_x = 28;            // posição do cano em relação ao player (ajuste olhando o jogo)
	shot_y = -24;
	shot_y_crouch = shot_y + 14;   // altura do tiro agachado (precisa vir depois do shot_y)
	shot_y_dash = shot_y + 6;      // altura do tiro durante o dash (ajuste olhando o jogo)  // <-- NOVO

	// ---- carga ----
	charge = 0;
	charge_snd = -1;
	charge_delay = 20;      // frames até a carga aparecer
	charge_mid = 50;        // carga média (nível 2)
	charge_full = 150;      // carga total (nível 3)
	charge_double = 300;    // carga dupla (nível 4): tiro duplo + slash_c  // <-- NOVO

	// ---- tiro duplo (nível 4, estilo MMX3) ---- // <-- NOVO
	// spr_zero_tiro_duplo (22 frames): 0-3 preparo, 4-9 tiro 1, 10-12 pausa, 13-14 preparo 2, 15-21 tiro 2
	double_phase        = 0;      // 0 = tiro 1, 1 = pausado esperando E, 2 = tiro 2, 3 = janela do slash_c
	double_idx          = 0;
	double_anim_spd     = 0.35;   // velocidade da animação
	double_shot1_frame  = 6;      // frame em que sai o 1º tiro
	double_pause_frame  = 12;     // frame onde a animação pausa esperando o 2º aperto de E
	double_shot2_frame  = 16;     // frame em que sai o 2º tiro
	double_slash_frame  = 18;     // a partir daqui o D (guardado) vira slash_c
	double_wait_max     = 90;     // frames esperando o 2º tiro; passou disso, cancela
	double_slash_window = 20;     // frames extras no último frame esperando o D pro slash_c
	double_timer        = 0;
	double_fired1       = false;
	double_fired2       = false;
	double_shoot_buffer = false;  // E apertado antes da pausa
	double_slash_buffer = false;  // D apertado depois do 2º tiro
	double_shot_x       = 40;     // posição do cano em relação ao player (ajuste olhando o jogo)
	double_shot_y       = -28;

	// ---- slash_c do nível 4 ---- // <-- NOVO
	lv4_slash_shoot      = true;  // true: o slash_c do tiro duplo também solta um obj_shot4
	lv4_slash_shot_frame = 3;     // frame do slash_c em que o obj_shot4 sai (primeiro frame ativo)
	lv4_shot_x           = 48;    // posição do obj_shot4 em relação ao player (ajuste olhando o jogo)
	lv4_shot_y           = -30;
	slash_c_pending      = false; // obj_shot4 ainda não saiu neste slash_c

	// ---- pose do buster (parado) ----
	buster_active = false;
	buster_phase = 0;                     // 0 = anima/loop, 1 = preso no frame 6, 2 = encerramento
	buster_idx = 0;
	buster_anim_spd = 0.35;               // velocidade da animação do buster
	buster_loop_start = 2;                // frame 3
	buster_hold_frame = 5;                // frame 6
	buster_end_frame = 6;                 // frame 7
	buster_hold_max = room_speed * 0.3;   // tempo preso no frame 6
	buster_hold = 0;
	buster_end_time = 6;                  // quantos frames o último frame fica na tela
	buster_end_timer = 0;
	buster_reshoot = false;               // true se atirou de novo durante a animação

	// ============================================================
	//  VIDA / LIFEBAR
	// ============================================================
	life_max = 12;            // mínimo 7
	life = life_max;
	continues = 2;

	lb_px_hp = 2;             // pixels de barra por 1 HP
	lb_low = 0.25;            // até 25% da vida a barra fica amarela
	lb_lag = life;            // vida "antiga": a parte vermelha do dano
	lb_lag_wait = 0;
	lb_lag_wait_max = 20;     // frames parado em vermelho antes de drenar
	lb_lag_spd = 0.25;        // HP por frame que o vermelho drena

	lb_x = 8;                 // posição do canto superior esquerdo do emblema
	lb_y = 80;                // a barra cresce PARA CIMA a partir daqui
	low_life_played = false;  // sinaliza vida baixa

	// ============================================================
	//  ESTADO INICIAL
	// ============================================================
	state = player_state_free;
}

function player_state_free() {
	
	var key_left = keyboard_check(vk_left);
	var key_right = keyboard_check(vk_right);
	var key_jump = keyboard_check_pressed(ord("S"))
	var key_jump_down = keyboard_check(ord("S"))
	var key_dash = keyboard_check_pressed(ord("A"));
	var key_attack = keyboard_check_pressed(ord("D"));
	var key_shoot = keyboard_check_pressed(ord("E"));
	var key_down = keyboard_check(vk_down);
	var key_up_hold = keyboard_check(vk_up);
	
	if (global.player_on == true)
	{
		var move = key_right - key_left != 0;
		var ground = place_meeting(x,y+1,obj_wall);
		var spd_max = dash_jump ? dash_force : move_spd_max;
		var crouching = ground and key_down and !move;

		// Pouso: estava no ar no frame anterior e agora está no chão
		if(ground and !was_ground){
			land_timer = land_time;
			audio_play_sound(snd_land, 0, false);
		}
		was_ground = ground;

		if(move){
			land_timer = 0;
			crouch_idx = 0;
			move_dir = point_direction(0,0,key_right - key_left,0);

			if(move_spd == 0 and !prewalk and !prewalk_done and ground){
				prewalk = true;
				prewalk_done = true;
				prewalk_time = prewalk_time_max;
				image_index = 0;
			}

			if(prewalk){
				sprite_index = spr_zero_prewalk;
				prewalk_time--;
				move_spd = 0;
				if(prewalk_time <= 0){
					prewalk = false;
				}
			}else{
				sprite_index = spr_zero_walk;
				move_spd = approach(move_spd,spd_max,acc);
			}
		}else{
			prewalk = false;
			prewalk_done = false;
			dash_jump = false;
			sprite_index = player_get_idle_sprite()
			move_spd = approach(move_spd,0,dcc);

			// agachar: desce até o último frame e segura; ao soltar, levanta ao contrário
			if(crouching){
				crouch_idx = min(crouch_idx + crouch_spd, sprite_get_number(spr_zero_crouch) - 1);
				sprite_index = spr_zero_crouch;
				image_index = floor(crouch_idx);
			}else if(ground and crouch_idx > 0){
				crouch_idx = max(crouch_idx - crouch_spd, 0);
				sprite_index = spr_zero_crouch;
				image_index = floor(crouch_idx);
			}

			if(land_timer > 0){
				sprite_index = spr_zero_land;
				image_index = (land_timer > land_time / 2) ? 0 : 1;
				land_timer--;
			}
		}

		can_move = approach(can_move,0,.5);
		if(can_move <= 0) hspd = lengthdir_x(move_spd,move_dir);

		if(hspd != 0){
			x_scale = sign(hspd);
		}

		var wall = place_meeting(x + 1,y,obj_wall) or place_meeting(x - 1,y,obj_wall);
		var wall_dir = place_meeting(x + 1,y,obj_wall) ? 1 : -1;

		if(ground){
			jump = false;
			dash_jump = false;
			air_anim = false;
			jump_count = jump_max;
			coyote_time = coyote_time_max;
			wall_phase = 0;
			wall_kick_timer = 0;
			air_dash_count = air_dash_max;   // tocou o chão: recarrega os dashes aéreos
		}else{
			coyote_time--;
			land_timer = 0;
			crouch_idx = 0;

			sprite_index = spr_zero_jump;

			if(!air_anim){
				air_anim = true;
				image_index = (vspd < 0) ? 0 : jump_fall_start;
			}

			if(vspd < 0){
				image_index = min(image_index + jump_rise_spd, jump_rise_end);
			}else{
				image_index = max(image_index, jump_fall_start);
				image_index = min(image_index + jump_fall_spd, jump_last);
			}
		}

		// ---- ESCADA: agarrar ----
		if(ladder_cooldown > 0) ladder_cooldown--;
		if(ladder_cooldown <= 0){
			// subir: segurar ↑ dentro da escada (tem prioridade sobre o pulo com ↑; use S para pular)
			if(key_up_hold and place_meeting(x,y,obj_ladder)){
				if(ladder_grab(false)) exit;
			}
			// descer pelo topo: no chão, ↓ com escada logo abaixo
			else if(ground and key_down and place_meeting(x,y+1,obj_ladder) and !place_meeting(x,y,obj_ladder)){
				if(ladder_grab(true)) exit;
			}
		}

		//Limitando a altura do nosso pulo
		if(!key_jump_down and vspd < 0 and jump){
			vspd = max(vspd,-jump_height / 2.3);
		}

		// ---- WALL KICK (tem prioridade sobre o pulo aéreo) ----
		var wall_kick = (wall and !ground and key_jump and coyote_time <= 0);

		if(wall_kick){
			jump_count = jump_max - 1;
			coyote_time = 0;
			vspd = 0;
			vspd-=jump_height;
			jump = true;
			can_move = 5;
			hspd = -wall_dir * wall_kick_spd;
			x_scale = -wall_dir;            // vira para longe da parede
			air_anim = false;
			wall_phase = 0;
			wall_kick_timer = wall_kick_time;
			prewalk = false;
		}
		else if(key_jump and coyote_time > 0 || key_jump and jump_count > 0)
		{
					var _first_jump = !jump;
					jump_count--;
					coyote_time = 0;
					vspd = 0;
					vspd-=jump_height;
					jump = true;
					prewalk = false;
					air_anim = false;
					land_timer = 0;
					crouch_idx = 0;
					audio_play_sound(snd_jump_voice,1,false);
					if (_first_jump)
					{
						audio_play_sound(snd_jump_sfx,1,false);
					}
		}

		// animação do wall kick (sobrescreve a de pulo)
		if(wall_kick_timer > 0 and !ground){
			var kn = sprite_get_number(spr_zero_wall_kick);
			sprite_index = spr_zero_wall_kick;
			image_index = min(floor((wall_kick_time - wall_kick_timer) * kn / wall_kick_time), kn - 1);
			wall_kick_timer--;
		}

		// ---- WALL CLING -> WALL SLIDE ----
		var sliding = wall and !ground and !wall_kick and (vspd > 1 or (wall_phase > 0 and vspd >= 0));

		if(sliding){
			jump_count = jump_max;
			vspd = 1;
			x_scale = wall_dir;             // de frente para a parede
			wall_kick_timer = 0;

			if(wall_phase == 0){
				wall_phase = 1;
				wall_anim = 0;
			}

			if(wall_phase == 1){
				sprite_index = spr_zero_wall_cling;
				wall_anim += wall_cling_spd;
				if(wall_anim >= sprite_get_number(spr_zero_wall_cling)){
					wall_phase = 2;
					sprite_index = spr_zero_wall_slide;
					image_index = 0;
				}else{
					image_index = floor(wall_anim);
				}
			}else{
				sprite_index = spr_zero_wall_slide;
			}
		}else if(!wall or ground){
			wall_phase = 0;
		}else if(vspd < 0){
			wall_phase = 0;
		}

		// ---- DASH ----
		// no chão: sempre pode; no ar: só se ainda tiver dash aéreo sobrando
		if(key_dash and dash and (ground or air_dash_count > 0)){
			buster_active = false;
			// (o shoot_timer NÃO é zerado: se estava atirando, continua atirando no dash)  // <-- NOVO
			var dir_key = key_right - key_left;
			if(dir_key != 0) x_scale = dir_key;
			dash_dir = (x_scale > 0) ? 0 : 180;
			move_dir = dash_dir;

			dash_air = !ground;
			if(dash_air) air_dash_count--;   // gasta um dash aéreo
			dash_jump = false;
			air_anim = false;
			land_timer = 0;
			crouch_idx = 0;
			wall_phase = 0;
			wall_kick_timer = 0;
			hspd = 0;
			vspd = 0;
			dash_time = 0;
			dash = false;
			prewalk = false;
			prewalk_done = true;
			alarm[0] = dash_delay;
			state = player_state_dash;
		}

		//Colidindo com o inimigo
		if(!ground and vspd > 0){
			var collision_e = instance_place(x,y+1,obj_enemy_parent);
			if(collision_e){
				vspd = 0;
				vspd-=jump_height;
				jump = false;
				air_anim = false;
				instance_destroy(collision_e.id);
			}
		}

		//Tomando dano do inimigo
		var enemy = instance_place(x+hspd,y,obj_enemy_01);

		if(enemy){
			hspd = 0;
			vspd-=5;
			damage_dir = point_direction(enemy.x,enemy.y,x,y);
			life-=1;
			prewalk = false;
			air_anim = false;
			dash_jump = false;
			crouch_idx = 0;
			wall_phase = 0;
			wall_kick_timer = 0;
			state = player_state_damage;
		}

		// ---- TIRO (busters) ----
		// aperta E: tiro normal (nível 1) na hora
		if(key_shoot and !key_attack){
			buster_shoot(ground and !move and !crouching);
		}
		// solta E: dispara o tiro carregado (nível 2 ou 3), se houver carga
		// (fica FORA do if acima, senão só roda no frame em que o E é apertado)
		if(!key_attack){
			if(buster_release_check(ground and !move and !crouching)) exit;   // começou o tiro duplo (nível 4)
		}

		// andando: troca pro walk_shoot mantendo o image_index
		if(shoot_timer > 0){
			shoot_timer--;
			if(ground and sprite_index == spr_zero_walk){
				sprite_index = spr_zero_walk_shoot;
			}
			// agachado (descendo, segurando ou levantando): troca pro crouch_shoot mantendo o image_index
			else if(ground and (crouching or crouch_idx > 0) and sprite_index == spr_zero_crouch){
				sprite_index = spr_zero_crouch_shoot;
			}
			// no ar: troca pro jump_shoot mantendo o image_index da subida/queda
			else if(!ground and sprite_index == spr_zero_jump){
				sprite_index = spr_zero_jump_shoot;
			}
		}

		// parado: pose do buster
		if(buster_active){
			if(!ground or move or crouching){
				buster_active = false;
			}else if(sprite_index == player_get_idle_sprite()){
				buster_update();
				if(buster_active){
					sprite_index = spr_zero_buster;
					image_index = floor(buster_idx);
				}
			}
		}

		// jump, land, buster, crouch, wall_cling e wall_kick são controlados por código; os outros usam a animação normal
		image_speed = (sprite_index == spr_zero_jump
					or sprite_index == spr_zero_land
					or sprite_index == spr_zero_buster
					or sprite_index == spr_zero_crouch
					or sprite_index == spr_zero_wall_cling
					or sprite_index = spr_zero_crouch_shoot
					or sprite_index == spr_zero_wall_kick) ? 0 : 1;
	
		//Ataque
		if(key_attack){
			if(wall and !ground)  slash_start("wall");
			else if(!ground)      slash_start("air");
			else if(key_down)     slash_start("crouch");
			else                  slash_start("a");
			exit;
		}
	}
}

function player_state_dash(){
	var key_dash_hold = keyboard_check(ord("A"));
	var key_jump = keyboard_check_pressed(ord("S")) || keyboard_check_pressed(vk_up) ;
	var ground = place_meeting(x,y+1,obj_wall);

	// soltar o E durante o dash dispara o tiro carregado
	buster_release_check(false);

	// ---- SWORD CANCEL: segurando o dash e apertando D, emenda no slash_a acelerado ----
	if(sword_cancel and key_dash_hold and ground and !dash_air and keyboard_check_pressed(ord("D"))){
		slash_start("a");
		exit;
	}

	// ---- DASH SHOOT: apertar E durante o dash atira sem parar de correr ---- // <-- NOVO
	if(keyboard_check_pressed(ord("E")) and !keyboard_check_pressed(ord("D"))){
		buster_shoot(false);
	}
	var dash_shooting = (shoot_timer > 0);   // o buster_shoot (e o tiro carregado) enchem o shoot_timer
	if(shoot_timer > 0) shoot_timer--;

	dash_time++;
	hspd = lengthdir_x(dash_force,dash_dir);
	x_scale = sign(hspd);
	if(dash_air) vspd = 0; // dash aéreo flutua; no chão a gravidade continua normal

	// Animação: arranque -> loop
	if(dash_time == 1){
		image_index = 0;
		image_speed = 1;
		audio_play_sound(snd_dash_start, 0, false);
	}else if(dash_time == dash_start_time){
		image_index = 0;
	}

	// escolhe o sprite da fase (arranque ou loop), com ou sem tiro, mantendo o image_index  // <-- NOVO
	if(dash_time < dash_start_time){
		sprite_index = dash_shooting ? spr_zero_dash_start_shoot : spr_zero_dash_start;
	}else{
		sprite_index = dash_shooting ? spr_zero_dash_shoot : spr_zero_dash;
	}

	// Dash-jump: pula mantendo a velocidade do dash
	if(key_jump and ground and !dash_air){
		audio_play_sound(snd_jump_voice,1,false);
		audio_play_sound(snd_jump_sfx,1,false);
		jump = true;
		jump_count = jump_max - 1;
		coyote_time = 0;
		vspd = -jump_height;
		move_spd = dash_force;
		move_dir = dash_dir;
		dash_jump = true;
		air_dash_count = 0;   // pulo com dash bloqueia o dash aéreo (recarrega ao tocar o chão)
		air_anim = false;
		land_timer = 0;
		sprite_index = spr_zero_jump;
		image_index = 0;
		image_speed = 0;
		state = player_state_free;
		exit;
	}

	// Fim do dash
	var blocked = place_meeting(x + x_scale,y,obj_wall);
	var timeout = dash_time >= dash_distance;
	var released = !key_dash_hold and dash_time >= dash_time_min;

	if(timeout or released or blocked){
		if(ground){
			dash_end_timer = 0;
			sprite_index = dash_shooting ? spr_zero_dash_end_shoot : spr_zero_dash_end;   // <-- NOVO
			image_index = 0;
			image_speed = 1;
			audio_play_sound(snd_dash_end, 0, false);
			state = player_state_dash_end;
		}else{
			move_spd = 0;
			hspd = 0;
			state = player_state_free;
		}
	}
}

function player_state_dash_end(){
	var ground = place_meeting(x,y+1,obj_wall);

	// soltar o E logo depois do dash também dispara o tiro carregado
	buster_release_check(false);

	// ---- SWORD CANCEL: ainda segurando o dash e apertando D na freada ----
	if(sword_cancel and keyboard_check(ord("A")) and ground and keyboard_check_pressed(ord("D"))){
		slash_start("a");
		exit;
	}

	// ---- DASH SHOOT na freada: também pode atirar ---- // <-- NOVO
	if(keyboard_check_pressed(ord("E")) and !keyboard_check_pressed(ord("D"))){
		buster_shoot(false);
	}
	var dash_shooting = (shoot_timer > 0);
	if(shoot_timer > 0) shoot_timer--;

	// troca entre freada normal e freada atirando, mantendo o image_index  // <-- NOVO
	sprite_index = dash_shooting ? spr_zero_dash_end_shoot : spr_zero_dash_end;

	dash_end_timer++;
	hspd = approach(hspd,0,dash_force / dash_end_time); // freia até zerar no último frame

	if(dash_end_timer >= dash_end_time or !ground){
		move_spd = 0;
		hspd = 0;
		state = player_state_free;
	}
}

function player_state_damage(){
	hspd = lengthdir_x(damage_recoil,damage_dir);

	damage_time = approach(damage_time,damage_distance,1);

	if(damage_time >= damage_distance){
		damage_time = 0;
		hspd = 0;
		move_spd = 0;
		state = player_state_free;
	}
}

// ============================================================
//  ESCADA
// ============================================================

// Agarra a escada. _from_top = true: está em pé no topo e desce (toca o ladder_top ao contrário)
function ladder_grab(_from_top){
	var lad = instance_place(x, _from_top ? y + 1 : y, obj_ladder);
	if(lad == noone) return false;

	// centraliza na escada
	x = floor((lad.bbox_left + lad.bbox_right + 1) / 2);

	hspd = 0;
	vspd = 0;
	move_spd = 0;
	prewalk = false;
	prewalk_done = false;
	air_anim = false;
	jump = false;
	dash_jump = false;
	land_timer = 0;
	crouch_idx = 0;
	wall_phase = 0;
	wall_kick_timer = 0;
	buster_active = false;
	shoot_timer = 0;
	jump_count = jump_max;
	coyote_time = 0;

	ladder_phase = 0;
	ladder_idx = 0;
	sprite_index = spr_zero_ladder_climb;
	image_index = 0;
	image_speed = 0;

	if(_from_top){
		ladder_phase = 2;
		ladder_top_y0 = y;
		ladder_top_idx = sprite_get_number(spr_zero_ladder_top);
		sprite_index = spr_zero_ladder_top;
		image_index = ladder_top_idx - 1;
	}

	state = player_state_ladder;
	return true;
}

// Sai da escada de volta pro estado livre
function ladder_release(){
	ladder_phase = 0;
	ladder_cooldown = 10;
	hspd = 0;
	vspd = 0;
	move_spd = 0;
	air_anim = false;
	state = player_state_free;
}

function player_state_ladder(){
	var key_up    = keyboard_check(vk_up);
	var key_down  = keyboard_check(vk_down);
	var key_jump  = keyboard_check_pressed(ord("S"));
	var key_shoot = keyboard_check_pressed(ord("E"));

	// sem gravidade nem movimento do Step: a escada move o y direto
	hspd = 0;
	vspd = 0;
	move_spd = 0;
	image_speed = 0;

	// tiro continua funcionando (sem pose própria)
	buster_release_check(false);
	if(key_shoot) buster_shoot(false);

	// ---- TRANSIÇÃO PELO TOPO ----
	if(ladder_phase != 0){
		var n = sprite_get_number(spr_zero_ladder_top);
		sprite_index = spr_zero_ladder_top;

		if(ladder_phase == 1){
			// subindo: toca o ladder_top e sobe ladder_top_h pixels até o chão
			ladder_top_idx += ladder_top_spd;
			image_index = min(floor(ladder_top_idx), n - 1);
			y = ladder_top_y0 - ladder_top_h * min(ladder_top_idx / n, 1);

			if(ladder_top_idx >= n){
				y = ladder_top_y0 - ladder_top_h;
				ladder_release();
				jump_count = jump_max;
			}
		}else{
			// descendo pelo topo: toca o ladder_top ao contrário
			ladder_top_idx -= ladder_top_spd;
			image_index = max(floor(ladder_top_idx), 0);
			y = ladder_top_y0 + ladder_top_h * (1 - clamp(ladder_top_idx / n, 0, 1));

			if(ladder_top_idx <= 0){
				y = ladder_top_y0 + ladder_top_h;
				ladder_phase = 0;
				ladder_idx = ladder_loop_start;
				sprite_index = spr_zero_ladder_climb;
				image_index = ladder_loop_start;
			}
		}
		exit;
	}

	// ---- SAIR PULANDO (cai da escada) ----
	if(key_jump){
		coyote_time = 0;
		jump = false;
		jump_count = jump_max - 1;
		ladder_release();
		exit;
	}

	// ---- SUBIR / DESCER ----
	var dirv = key_down - key_up;   // -1 = sobe, 1 = desce
	sprite_index = spr_zero_ladder_climb;

	if(dirv < 0){
		// chegou perto do topo? passa por cima
		if(!place_meeting(x, y - ladder_top_h, obj_ladder)){
			ladder_phase = 1;
			ladder_top_y0 = y;
			ladder_top_idx = 0;
			exit;
		}
		repeat(ladder_spd) y -= 1;
	}else if(dirv > 0){
		var left_ladder = false;
		repeat(ladder_spd){
			// chegou no chão embaixo da escada
			if(place_meeting(x, y + 1, obj_wall) and !place_meeting(x, y, obj_wall)){
				left_ladder = true;
				break;
			}
			y += 1;
		}
		if(left_ladder){
			ladder_release();
			exit;
		}
	}

	// animação: só anda enquanto se move (frame 0 = agarrar, 1..fim = loop)
	var cn = sprite_get_number(spr_zero_ladder_climb);
	if(dirv != 0){
		ladder_idx += ladder_anim_spd;
		if(ladder_idx < ladder_loop_start) ladder_idx = ladder_loop_start;
		if(ladder_idx >= cn) ladder_idx = ladder_loop_start;
	}
	image_index = floor(ladder_idx);

	// saiu da escada por baixo (sem chão)
	if(!place_meeting(x, y, obj_ladder)){
		ladder_release();
		exit;
	}

	// dano continua valendo na escada
	player_take_damage();
}

function slash_start(_type){
	slash_type   = _type;
	slash_buffer = false;
	slash_c_pending = false;   // só o slash_c do tiro duplo liga isso (depois de chamar o slash_start)
	sword_buffer = false;
	buster_active = false;
	buster_charge_stop();   // zera a carga e corta o som de carga
	shoot_timer = 0;
	image_index  = 0;
	image_speed  = slash_speed;

	// sword cancel: segurando o dash (A), os golpes do chão saem acelerados
	if(sword_cancel and keyboard_check(ord("A")) and (_type == "a" or _type == "a_end" or _type == "b" or _type == "c")){
		image_speed = sword_cancel_speed;
	}

	switch(_type){
		case "a":
			sprite_index = spr_zero_slash_a;
			audio_play_sound(snd_slash_a, 0, false);
			audio_play_sound(snd_z_saber, 0, false);
			break;
		case "a_end":
			sprite_index = spr_zero_slash_a_end;
			break;
		case "b":
			sprite_index = spr_zero_slash_b;
			audio_play_sound(snd_slash_b, 0, false);
			audio_play_sound(snd_z_saber, 0, false);
			break;
		case "c":
			sprite_index = spr_zero_slash_c;
			audio_play_sound(snd_slash_c, 0, false);
			audio_play_sound(snd_z_saber, 0, false);
			break;
		case "air":
			sprite_index = spr_zero_air_slash;
			audio_play_sound(snd_slash_b, 0, false);
			audio_play_sound(snd_z_saber, 0, false);
			break;
		case "land":
			sprite_index = spr_zero_land_slash;
			audio_play_sound(snd_z_saber, 0, false);
			break;
		case "crouch":
			audio_play_sound(snd_slash_c, 0, false);
			sprite_index = spr_zero_crouch_slash;
			audio_play_sound(snd_z_saber, 0, false);
			break;
		case "wall":
			sprite_index = spr_zero_wall_slash;
			audio_play_sound(snd_z_saber, 0, false);
			break;
	}

	// limpa flags do estado livre
	prewalk = false;
	air_anim = false;
	land_timer = 0;
	dash_jump = false;
	crouch_idx = 0;
	wall_kick_timer = 0;
	if(_type != "wall") wall_phase = 0;

	// no chão a espada trava o movimento
	if(_type != "air" and _type != "wall"){
		move_spd = 0;
		hspd = 0;
	}
	state = player_state_slash;
}

// Retângulo de dano [x1,y1,x2,y2] relativo ao player, virado para a direita.
// Só existe nos frames ativos. AJUSTE ESSES VALORES olhando o jogo.
function slash_hitbox(){
	var f = floor(image_index);
	switch(sprite_index){
		case spr_zero_slash_a:      if(f >= 2 and f <= 6) return [0,-48,60,4];    break;
		case spr_zero_slash_b:      if(f >= 2 and f <= 6) return [-8,-52,64,4];   break;
		case spr_zero_slash_c:      if(f >= 3 and f <= 9) return [-30,-70,64,10]; break;
		case spr_zero_air_slash:    if(f >= 2 and f <= 5) return [-40,-60,55,10]; break;
		case spr_zero_land_slash:   if(f >= 1 and f <= 4) return [-40,-60,55,10]; break;
		case spr_zero_crouch_slash: if(f >= 1 and f <= 3) return [0,-26,60,4];    break;
		case spr_zero_wall_slash:   if(f >= 2 and f <= 7) return [0,-52,60,4];    break;
	}
	return undefined;
}

// Primeiro frame em que o sword cancel pode recomeçar o slash_a: o último frame ativo do golpe
// (o golpe ainda acerta nesse frame, mas o resto da animação é cortado).
// AJUSTE olhando o jogo: número menor = spam mais rápido.
function slash_cancel_frame(){
	switch(sprite_index){
		case spr_zero_slash_a:      return 6;
		case spr_zero_slash_a_end:  return 0;   // já é só recuperação
		case spr_zero_slash_b:      return 6;
		case spr_zero_slash_c:      return 9;
		case spr_zero_air_slash:    return 5;
		case spr_zero_land_slash:   return 4;
		case spr_zero_crouch_slash: return 3;
		case spr_zero_wall_slash:   return 7;
	}
	return 9999;   // sprite desconhecido: nunca cancela
}

function player_take_damage(){
	var enemy = instance_place(x+hspd,y,obj_enemy_01);
	if(enemy){
		hspd = 0;
		vspd-=5;
		damage_dir = point_direction(enemy.x,enemy.y,x,y);
		life-=1;
		prewalk = false;
		air_anim = false;
		dash_jump = false;
		crouch_idx = 0;
		wall_phase = 0;
		wall_kick_timer = 0;
		ladder_phase = 0;
		ladder_cooldown = 15;
		state = player_state_damage;
		return true;
	}
	return false;
}

function player_state_slash(){
	var key_attack = keyboard_check_pressed(ord("D"));
	var ground = place_meeting(x,y+1,obj_wall);
	var wall = place_meeting(x + 1,y,obj_wall) or place_meeting(x - 1,y,obj_wall);
	var finished = (image_index + image_speed >= image_number);

	// direção do golpe (na parede o golpe vai para longe dela)
	var dir = (slash_type == "wall") ? -x_scale : x_scale;

	// ---- HITBOX ----
	var hb = slash_hitbox();
	if(!is_undefined(hb)){
		var xa = x + hb[0] * dir;
		var xb = x + hb[2] * dir;
		var target = collision_rectangle(min(xa,xb), y + hb[1], max(xa,xb), y + hb[3], obj_enemy_parent, false, true);
		if(target) instance_destroy(target);
	}

	// ---- obj_shot4 do slash_c do nível 4 ----
	if(slash_c_pending and slash_type == "c" and floor(image_index) >= lv4_slash_shot_frame){
		slash_c_pending = false;
		var s4 = instance_create_layer(x + lv4_shot_x * x_scale, y + lv4_shot_y, layer, obj_shot4);
		s4.hspd = s4.spd * x_scale;
		s4.image_xscale = x_scale;
	}

	// ---- SWORD CANCEL: segura A (dash) e fica apertando D (espada) ----
	// Cada aperto de D fica guardado e, a partir do último frame ativo do golpe,
	// corta o resto da animação e recomeça o slash_a (acelerado pelo slash_start).
	var spam_type = (slash_type == "a" or slash_type == "a_end" or slash_type == "b" or slash_type == "c");
	if(sword_cancel and keyboard_check(ord("A")) and ground and spam_type){
		if(key_attack) sword_buffer = true;

		if(sword_buffer and floor(image_index) >= slash_cancel_frame()){
			slash_start("a");
			exit;
		}
	}

	switch(slash_type){

		// ===== COMBO NO CHÃO: A -> B -> C =====
		case "a":
		case "b":
		case "c":
			hspd = 0;
			move_spd = 0;

			if(!ground){ state = player_state_free; break; } // caiu da plataforma

			// buffer: D na segunda metade da animação encadeia o próximo golpe
			if(key_attack and image_index >= image_number * 0.4) slash_buffer = true;

			if(finished){
				if(slash_type == "a"){
					if(slash_buffer) slash_start("b"); else slash_start("a_end");
				}else if(slash_type == "b"){
					if(slash_buffer) slash_start("c"); else state = player_state_free;
				}else{
					state = player_state_free;
				}
			}
			break;

		// ===== RECUPERAÇÃO DO GOLPE A =====
		case "a_end":
			hspd = 0;
			move_spd = 0;
			if(!ground){ state = player_state_free; break; }
			if(key_attack){ slash_start("a"); break; }  // pode recomeçar o combo
			if(finished) state = player_state_free;
			break;

		// ===== AGACHADO =====
		case "crouch":
			hspd = 0;
			move_spd = 0;
			if(!ground){ state = player_state_free; break; }
			if(finished){
				// se ainda está segurando ↓, volta já agachado (sem replay da descida)
				if(keyboard_check(vk_down)) crouch_idx = sprite_get_number(spr_zero_crouch) - 1;
				state = player_state_free;
			}
			break;

		// ===== NO AR (e pouso) =====
		case "air":
			if(ground){
				// pousou no meio do golpe: continua na animação de pouso
				var idx = image_index;
				slash_start("land");
				image_index = min(idx, image_number - 1);
				break;
			}
			if(finished){
				air_anim = false;
				state = player_state_free;
			}
			break;

		case "land":
			hspd = 0;
			move_spd = 0;
			if(finished) state = player_state_free;
			break;

		// ===== NA PAREDE =====
		case "wall":
			if(ground or !wall){ state = player_state_free; break; }
			if(vspd > 1) vspd = 1;      // continua deslizando devagar
			hspd = 0;
			if(finished){
				air_anim = false;
				wall_phase = 2;          // volta direto pro slide, sem repetir o cling
				state = player_state_free;
			}
			break;
	}

	// dano continua valendo durante o golpe
	if(state == player_state_slash) player_take_damage();
}

// ============================================================
//  BUSTER
// ============================================================

// _standing: true se está parado no chão (usa a pose do spr_zero_buster)
// _lv: 1 = tiro normal, 2 = carga média, 3 = carga total
function buster_shoot(_standing, _lv = 1){
	var obj = (_lv >= 3) ? obj_shot3 : ((_lv == 2) ? obj_shot2 : obj_shot1);

	// altura do tiro: agachado atira mais baixo, no dash tem altura própria  // <-- NOVO
	var sy = shot_y;
	if(sprite_index == spr_zero_crouch) sy = shot_y_crouch;
	else if(state == player_state_dash or state == player_state_dash_end) sy = shot_y_dash;

	var s = instance_create_layer(x + shot_x * x_scale, y + sy, layer, obj);
	s.hspd = s.spd * x_scale;
	s.image_xscale = x_scale;
	shoot_timer = shoot_time;   // usado pelo walk_shoot, jump_shoot e dash_shoot
	// audio_play_sound(snd_buster, 0, false);

	if(_standing){
		if(!buster_active){
			buster_active = true;
			buster_phase = 0;
			buster_idx = 0;
			buster_reshoot = false;
		}else{
			buster_reshoot = true;
		}
	}
}

// Zera a carga e corta o som de carregamento (subida ou loop)
function buster_charge_stop(){
	charge = 0;
	if(charge_snd != -1){
		audio_stop_sound(charge_snd);
		charge_snd = -1;
	}
}

// Chamar todo frame no Step do player, ANTES de rodar o state:
//   if(global.player_on) buster_charge_update();
function buster_charge_update(){
	// espada e dano cancelam a carga
	if(state == player_state_slash or state == player_state_damage or state == player_state_double_shot){
		buster_charge_stop();
		return;
	}
	if(keyboard_check(ord("E"))){
		charge++;

		// começa a subida quando a carga aparece (igual ao MMX)
		if(charge == charge_delay){
			charge_snd = audio_play_sound(snd_charge, 1, false);
		}

		// carga total: corta a subida e entra o loop
		if(charge == charge_full){
			if(charge_snd != -1) audio_stop_sound(charge_snd);
			charge_snd = audio_play_sound(snd_charge_max, 1, true);
		}
	}else if(!keyboard_check_released(ord("E"))){
		buster_charge_stop();   // no frame da soltura a carga ainda precisa existir
	}
}

// Ao soltar E: dispara o tiro carregado, se houver carga suficiente
// Retorna true se começou o tiro duplo (nível 4, só parado no chão)
function buster_release_check(_standing){
	if(!keyboard_check_released(ord("E"))) return false;
	var lv = 1;
	if(charge >= charge_double and _standing) lv = 4;
	else if(charge >= charge_full) lv = 3;
	else if(charge >= charge_mid) lv = 2;
	buster_charge_stop();   // zera a carga e corta o som

	if(lv >= 4){
		double_shot_start();
		return true;
	}
	if(lv >= 2) buster_shoot(_standing, lv);
	return false;
}

// ============================================================
//  TIRO DUPLO (nível 4)
// ============================================================

function double_shot_start(){
	buster_active = false;
	shoot_timer = 0;
	prewalk = false;
	air_anim = false;
	land_timer = 0;
	crouch_idx = 0;
	hspd = 0;
	move_spd = 0;

	double_phase = 0;
	double_idx = 0;
	double_timer = 0;
	double_fired1 = false;
	double_fired2 = false;
	double_shoot_buffer = false;
	double_slash_buffer = false;

	sprite_index = spr_zero_tiro_duplo;
	image_index = 0;
	image_speed = 0;
	state = player_state_double_shot;
}

function double_shot_fire(){
	var s = instance_create_layer(x + double_shot_x * x_scale, y + double_shot_y, layer, obj_shot3);
	s.hspd = s.spd * x_scale;
	s.image_xscale = x_scale;
}

function double_shot_end(){
	double_phase = 0;
	image_index = 0;
	image_speed = 1;
	state = player_state_free;
}

function player_state_double_shot(){
	var key_shoot  = keyboard_check_pressed(ord("E"));
	var key_attack = keyboard_check_pressed(ord("D"));
	var ground = place_meeting(x,y+1,obj_wall);
	var last = sprite_get_number(spr_zero_tiro_duplo) - 1;

	hspd = 0;
	move_spd = 0;
	image_speed = 0;
	sprite_index = spr_zero_tiro_duplo;

	if(!ground){ double_shot_end(); exit; }   // caiu da plataforma

	switch(double_phase){

		// ===== PREPARO + 1º TIRO, até pausar =====
		case 0:
			if(key_shoot) double_shoot_buffer = true;   // se apertar E antes da pausa, já vale
			double_idx += double_anim_spd;

			if(!double_fired1 and double_idx >= double_shot1_frame){
				double_fired1 = true;
				double_shot_fire();
			}
			if(double_idx >= double_pause_frame){
				double_idx = double_pause_frame;
				double_phase = 1;
				double_timer = double_wait_max;
			}
			break;

		// ===== PAUSADO: espera apertar E de novo =====
		case 1:
			double_idx = double_pause_frame;
			if(key_shoot or double_shoot_buffer){
				double_shoot_buffer = false;
				double_phase = 2;
			}else{
				double_timer--;
				if(double_timer <= 0){ double_shot_end(); exit; }   // desistiu: cancela
			}
			break;

		// ===== RETOMA: 2º TIRO =====
		case 2:
			// (o E que retomou a animação já foi gasto; só vale como slash_c depois do 2º tiro sair)
			double_idx += double_anim_spd;

			if(!double_fired2 and double_idx >= double_shot2_frame){
				double_fired2 = true;
				double_shot_fire();
			}
			if(double_idx >= last){
				double_idx = last;
				double_phase = 3;
				double_timer = double_slash_window;
			}
			break;

		// ===== FIM: segura o último frame esperando o D =====
		case 3:
			double_timer--;
			if(double_timer <= 0 and !double_slash_buffer){ double_shot_end(); exit; }
			break;
	}

	// ---- depois dos 2 tiros, D ou E (um 3º "tiro") emenda no slash_c ----
	if(double_fired2){
		if(key_attack or key_shoot) double_slash_buffer = true;
		if(double_slash_buffer and double_idx >= double_slash_frame){
			slash_start("c");
			if(lv4_slash_shoot) slash_c_pending = true;   // este slash_c também solta o obj_shot4
			exit;
		}
	}

	image_index = floor(double_idx);

	// dano continua valendo durante o tiro duplo
	player_take_damage();
}

function buster_update(){
	switch(buster_phase){

		// anima até o frame 6; se atirou de novo, volta pro frame 3
		case 0:
			buster_idx += buster_anim_spd;
			if(buster_idx >= buster_hold_frame){
				buster_idx = buster_hold_frame;
				if(buster_reshoot){
					buster_reshoot = false;
					buster_idx = buster_loop_start;
				}else{
					buster_phase = 1;
					buster_hold = buster_hold_max;
				}
			}
			break;

		// preso no frame 6 por meio segundo
		case 1:
			if(buster_reshoot){
				buster_reshoot = false;
				buster_idx = buster_loop_start;
				buster_phase = 0;
			}else{
				buster_hold--;
				if(buster_hold <= 0){
					buster_phase = 2;
					buster_idx = buster_end_frame;
					buster_end_timer = buster_end_time;
				}
			}
			break;

		// encerramento
		case 2:
			if(buster_reshoot){
				buster_reshoot = false;
				buster_idx = buster_loop_start;
				buster_phase = 0;
			}else{
				buster_end_timer--;
				if(buster_end_timer <= 0) buster_active = false;
			}
			break;
	}
}
	
function player_damage(_amount){
	life = max(life - _amount, 0);
	lb_lag_wait = lb_lag_wait_max;   // o pedaço perdido fica vermelho um instante
	if(life <= 0){
		// TODO: morte (animação, game over, etc.)
	}
}

function player_heal(_amount){
	life = min(life + _amount, life_max);
}

// Aumenta a vida máxima (heart tank): a barra ganha tubo para cima
function player_life_max_add(_amount){
	life_max += _amount;
	life += _amount;
	lb_lag = life;
}


// ---- LIFEBAR ----

function lifebar_update(){
	var is_low = (life > 0 and life <= life_max * lb_low);

	if(is_low and !low_life_played){
		low_life_played = true;
		audio_play_sound(snd_low_life, 0, false);
	}else if(!is_low and life > life_max * lb_low){
		// se ele se curar acima do limite e voltar pro amarelo depois, pode tocar de novo
		low_life_played = false;
	}

	if(lb_lag < life) lb_lag = life;          // curou: o vermelho acompanha
	if(lb_lag > life){
		if(lb_lag_wait > 0){
			lb_lag_wait--;
		}else{
			lb_lag = max(lb_lag - lb_lag_spd, life);   // o vermelho drena
		}
	}
}

// _x, _y = canto superior esquerdo do emblema (spr_lifebar_start)
function lifebar_draw(_x, _y){
	var H = max(life_max * lb_px_hp, 14);   // altura do miolo em pixels
	var M = H - 14;                          // parte do meio (7 do começo + 7 do fim já contam)
	var n = M div 16;                        // segmentos inteiros
	var r = M mod 16;                        // sobra
	var mx = _x + 6;                         // o tubo do meio fica 6px à direita do começo

	// meio: empilha de baixo para cima
	for(var k = 0; k < n; k++){
		draw_sprite(spr_lifebar_mid, 0, mx, _y - 16 * (k + 1));
	}
	// sobra: pedaço cortado do meio, logo abaixo da tampa
	if(r > 0){
		draw_sprite_part(spr_lifebar_mid, 0, 0, 1, 14, r, mx, _y + 1 - M);
	}
	// fim (tampa) e começo (emblema)
	draw_sprite(spr_lifebar_end, 0, mx, _y + 4 - H);
	draw_sprite(spr_lifebar_start, 0, _x, _y);

	// quantidade de vidas dentro do círculo à direita do emblema
	var _prev_halign = draw_get_halign();
	var _prev_valign = draw_get_valign();
	var _prev_col    = draw_get_colour();

	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_colour(c_white);

	draw_set_font(fnt_gui);
	draw_set_colour(c_red);
	draw_text(_x + 26.5, _y + 17, string(ceil(continues)));

	draw_set_halign(_prev_halign);
	draw_set_valign(_prev_valign);
	draw_set_colour(_prev_col);

	// preenchimento: verde (ou amarelo se estiver baixa) e o vermelho do dano
	var col_green  = make_colour_rgb(8, 211, 66);
	var col_yellow = make_colour_rgb(255, 235, 99);
	var col_red    = make_colour_rgb(198, 32, 16);

	var col = (life <= life_max * lb_low) ? col_yellow : col_green;
	var p_life = life * lb_px_hp;
	var p_lag  = round(lb_lag * lb_px_hp);

	lifebar_fill(_x, _y, 0, p_life, col);
	lifebar_fill(_x, _y, p_life, p_lag, col_red);
}

// Pinta os pixels [_lo, _hi) do miolo, contando de baixo para cima
function lifebar_fill(_x, _y, _lo, _hi, _col){
	if(_hi <= _lo) return;
	draw_set_colour(_col);
	// pixel p fica na linha y = _y + 7 - p ; miolo em x = _x+10 .. _x+14
	draw_rectangle(_x + 10, _y + 8 - _hi, _x + 14, _y + 7 - _lo, false);
	draw_set_colour(c_white);
}

function player_get_idle_sprite(){
	if(life > 0 and life <= life_max * lb_low){
		return spr_zero_idle_lowhp;
	}
	return spr_zero_idle;
}

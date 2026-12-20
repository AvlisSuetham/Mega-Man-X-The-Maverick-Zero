if(global.player_on = true)
{
	var dashing = (state == zero_state_dash) or dash_jump;

	// 1) rastro
	if(dashing){
		trail_timer++;
		if(trail_timer >= trail_interval){
			trail_timer = 0;
			array_push(trail,{
				x: x,
				y: y,
				spr: sprite_index,
				img: image_index,
				xs: x_scale,
				alpha: trail_alpha
			});
		}
	}else{
		trail_timer = trail_interval;
	}

	// 2) desenha o rastro (vermelho normal, roxo no black, rosa/roxo no nightmare)
	var trail_col;
	switch(global.zero_armor){
		case 1:  trail_col = make_colour_rgb(160,60,255); break;   // black
		case 2:  trail_col = make_colour_rgb(190,80,230); break;   // nightmare
		default: trail_col = make_colour_rgb(255,30,30);  break;   // normal
	}

	gpu_set_fog(true,trail_col,0,1);
	for(var i = array_length(trail) - 1; i >= 0; i--){
		var t = trail[i];
		draw_sprite_ext(t.spr,t.img,t.x,t.y,t.xs,1,0,c_white,t.alpha);
		t.alpha -= trail_fade;
		if(t.alpha <= 0) array_delete(trail,i,1);
	}
	gpu_set_fog(false,c_white,0,0);

	// cor da carga por nível (0 = fraco, 1 = médio, 2 = forte, 3 = duplo/nível 4)
	var charging = (charge >= charge_delay);
	var lv = 0;
	var cc = c_white;   // cor atual do pisca

	if(charging){
		if(charge >= charge_double)    lv = 3;
		else if(charge >= charge_full) lv = 2;
		else if(charge >= charge_mid)  lv = 1;
		else                           lv = 0;

		var col_a, col_b;

		if(global.zero_armor == 2){
			// ---- NIGHTMARE: só tons de rosa e roxo ----
			switch(lv){
				case 0:
					col_a = make_colour_rgb(190,130,240);   // lilás
					col_b = make_colour_rgb(235,205,255);   // lilás claro
					break;
				case 1:
					col_a = make_colour_rgb(150,60,255);    // roxo
					col_b = make_colour_rgb(210,160,255);   // roxo claro
					break;
				case 2:
					col_a = make_colour_rgb(255,100,200);   // rosa
					col_b = make_colour_rgb(255,175,230);   // rosa claro
					break;
				default:
					col_a = make_colour_rgb(255,60,220);    // magenta
					col_b = make_colour_rgb(170,50,255);    // roxo vivo
					break;
			}
		}else{
			// ---- NORMAL e BLACK: níveis 1 a 3 iguais ----
			switch(lv){
				case 0:
					col_a = make_colour_rgb(40,255,80);     // verde
					col_b = make_colour_rgb(190,255,200);   // verde claro
					break;
				case 1:
					col_a = make_colour_rgb(30,110,255);    // azul
					col_b = make_colour_rgb(160,215,255);   // azul claro
					break;
				case 2:
					col_a = make_colour_rgb(255,120,180);   // rosa
					col_b = make_colour_rgb(255,30,30);     // vermelho
					break;
				default:
					if(global.zero_armor == 1){
						col_a = make_colour_rgb(160,60,255);    // black: roxo
						col_b = make_colour_rgb(235,190,255);   // lilás claro
					}else{
						col_a = make_colour_rgb(255,200,40);    // normal: dourado
						col_b = make_colour_rgb(255,245,170);   // dourado claro
					}
					break;
			}
		}

		// velocidade do pisca: mais rápido nos níveis maiores (6, 4, 2 e 1 frames)
		var blink_rate = max(1, 6 - lv * 2);
		cc = ((charge div blink_rate) mod 2 == 0) ? col_a : col_b;
	}

	// 3) aura de carga (pulsando forte, na cor do nível)
	var flash = false;

	if(charging){
		// pulso mais rápido e mais profundo
		var pulse = 0.5 + 0.5 * sin(charge * (0.4 + lv * 0.25));
		var a = clamp(0.1 + 0.7 * pulse + lv * 0.15, 0, 1);

		// a espessura do contorno também pulsa
		var aura_size = 0.5;   // 1 = tamanho atual, 0.5 = metade, 0.3 = bem fino
		var o = max(1, round((1 + lv + pulse * (1 + lv)) * aura_size));

		gpu_set_blendmode(bm_add);
		gpu_set_fog(true,cc,0,1);

		// contorno interno
		for(var k = 0; k < 8; k++){
			draw_sprite_ext(sprite_index,image_index,
				x + lengthdir_x(o,k * 45),y + lengthdir_y(o,k * 45),
				x_scale,1,0,c_white,a);
		}

		// brilho externo, mais largo e fraco (a partir da carga média)
		if(lv >= 1){
			for(var k = 0; k < 8; k++){
				draw_sprite_ext(sprite_index,image_index,
					x + lengthdir_x(o + 1,k * 45),y + lengthdir_y(o + 1,k * 45),
					x_scale,1,0,c_white,a * 0.4);
			}
		}

		gpu_set_fog(false,c_white,0,0);
		gpu_set_blendmode(bm_normal);

		flash = (lv >= 2 and ((charge div 4) mod 2 == 0));
	}

	// 4) player por cima
	switch (global.zero_armor) {
		case 1: shader_set(sh_zero_black);     break;
		case 2:
			shader_set(sh_zero_nightmare);
			shader_set_uniform_f(shader_get_uniform(sh_zero_nightmare, "u_shot"), 0);
			break;
	}

	draw_sprite_ext(sprite_index, image_index, x, y, x_scale, 1, 0, c_white, 1);

	if (global.zero_armor != 0) shader_reset();
	
	// 5) sombra branca piscando durante a invencibilidade
	if(invincible_timer > 0 and state != state_damage and ((invincible_timer div 3) mod 2 == 0)){
		gpu_set_fog(true,c_white,0,1);   // pinta todos os pixels do sprite de branco
		draw_sprite_ext(sprite_index,image_index,x,y,x_scale,1,0,c_white,1);
		gpu_set_fog(false,c_white,0,0);
	}

	// 6) efeito spr_charge (alpha pulsando, na cor do nível)
	if(charging){
		// alpha pulsando, mais forte nos níveis maiores
		var ca = 0.35 + 0.35 * (0.5 + 0.5 * sin(charge * 0.35)) + lv * 0.1;
		ca = clamp(ca,0,1);

		// animação: acelera conforme o nível
		var frame = (charge * (0.25 + lv * 0.15)) mod sprite_get_number(spr_charge);

		gpu_set_blendmode(bm_add);
		draw_sprite_ext(spr_charge,frame,x,y,x_scale,1,0,cc,ca);
		gpu_set_blendmode(bm_normal);
	}
}

// ============================================================
//  SCR_CHAR: tudo que vale para TODOS os personagens (X e Zero)
//
//  O que é só de um personagem fica no script dele (scr_zero, scr_x...).
//  Aqui ficam: status globais, vida, lifebar, dano e invulnerabilidade.
//
//  COMO USAR
//    Game Start (uma vez) ....... char_init();
//    Create do obj_player ....... zero_init();            (e dentro dele: char_life_init())
//    Step do obj_player ......... char_invincible_update();   // antes de rodar o state
//    Draw GUI ................... lifebar_update(); lifebar_draw(lb_x, lb_y);
//    Inimigos / espinhos ........ char_damage(n);  (ou o zero_take_damage, que já chama)
//    Itens ...................... char_heal(n);  char_life_max_add(3);
//    Trocar de personagem ....... char_set("Zero");  // ou "X"
// ============================================================


// ============================================================
//  STATUS GLOBAIS
// ============================================================
function char_init() {
	global.char = "Zero";
	char_get();

	// ---- Zero ----
	global.zero_life_max = 12;   // Cada Heart-Tank tem que custar 3 pontos para fazer 1 barra de vida cheia
	global.sword_cancel = 1;
	global.lvl4_sword_shot = 1;
	global.zero_armor = 0;       // 0 = normal, 1 = sh_zero_black, 2 = sh_zero_nightmare

	// ---- X ---- (ajuste quando o X entrar no jogo)
	global.x_life_max = 12;

	// ---- Status compartilhados ----
	global.continues = 2;
}

// Escolhe o personagem ativo e atualiza o que depende dele
function char_set(_char) {
	global.char = _char;
	char_get();
}

// Atualiza o que depende do personagem ativo (hoje: o objeto de intro)
function char_get() {
	if (global.char == "Zero")
	{
		global.char_intro = obj_player_zero_intro;
	}
	// else if (global.char == "X")
	// {
	//     global.char_intro = obj_player_x_intro;
	// }
}

// Vida máxima do personagem ativo
function char_life_max() {
	switch (global.char) {
		case "X":    return global.x_life_max;
		default:     return global.zero_life_max;   // "Zero"
	}
}

// Aumenta a vida máxima do personagem ativo (heart tank): a barra ganha tubo para cima
function char_life_max_add(_amount){
	switch (global.char) {
		case "X":    global.x_life_max += _amount;    break;
		default:     global.zero_life_max += _amount; break;
	}
	life += _amount;
	lb_lag = life;
}


// ============================================================
//  VIDA / LIFEBAR / INVULNERABILIDADE (variáveis do obj_player)
//  Chamar dentro do zero_init() (e do x_init(), quando existir).
// ============================================================
function char_life_init(){
	invincible_time  = room_speed;   // 1 segundo de invulnerabilidade
	invincible_timer = 0;

	life = char_life_max();
	lb_px_hp = 2;             // pixels de barra por 1 HP
	lb_low = 0.25;            // até 25% da vida a barra fica amarela
	lb_lag = life;            // vida "antiga": a parte vermelha do dano
	lb_lag_wait = 0;
	lb_lag_wait_max = 20;     // frames parado em vermelho antes de drenar
	lb_lag_spd = 0.25;        // HP por frame que o vermelho drena
	lb_overflow = 36;   // a partir daqui, o excedente vira a camada azul
	lb_blue_inset = 0;  // pixels de margem de cada lado (0 = largura total, 1 = mais fina por dentro)
	lb_x = 8;                 // posição do canto superior esquerdo do emblema
	lb_y = 80;                // a barra cresce PARA CIMA a partir daqui
	low_life_played = false;  // sinaliza vida baixa
}

// true se a vida está na faixa baixa (barra amarela, idle cansado, som de alerta)
function char_is_low_life(){
	return (life > 0 and life <= char_life_max() * lb_low);
}

// Tira vida (use em inimigos, espinhos, etc.)
function char_damage(_amount){
	life = max(life - _amount, 0);
	lb_lag_wait = lb_lag_wait_max;   // o pedaço perdido fica vermelho um instante
	if(life <= 0){
		// TODO: morte (animação, game over, etc.)
	}
}

function char_heal(_amount){
	life = min(life + _amount, char_life_max());
}

// Chamar todo frame no Step do player, ANTES de rodar o state
// (junto do buster_charge_update):  char_invincible_update();
// Precisa que o personagem defina  state_damage = <seu_estado_de_dano>  no init (ex.: zero_init).
function char_invincible_update(){
	if(invincible_timer > 0) invincible_timer--;

	// pisca enquanto está invulnerável (na animação de dano o sprite já pisca sozinho)
	if(invincible_timer > 0 and state != state_damage){
		image_alpha = ((invincible_timer div 3) mod 2 == 0) ? 1 : 0.3;
	}else{
		image_alpha = 1;
	}
}


// ============================================================
//  DANO EM INIMIGOS (espada e tiros de qualquer personagem usam esta função)
// ============================================================
// Tira vida de um inimigo (espada e tiros usam esta função).
// O inimigo (obj_enemy_parent) precisa ter hp e hit_flash no Create.
function enemy_take_damage(_enemy, _amount){
	with(_enemy){
		hp -= _amount;
		hit_flash = 4;   // pisca em branco no Draw do inimigo
		// audio_play_sound(snd_enemy_hit, 0, false);
		if(hp <= 0) instance_destroy();
	}
}


// ---- LIFEBAR ----

function lifebar_update(){
	var is_low = char_is_low_life();

	if(is_low and !low_life_played){
		low_life_played = true;
		audio_play_sound(snd_low_life, 0, false);
	}else if(!is_low and life > char_life_max() * lb_low){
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
	var H = max(min(char_life_max(), lb_overflow) * lb_px_hp, 14);   // o tubo para de crescer em lb_overflow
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
	draw_set_colour(c_aqua);
	draw_text(_x + 26, _y + 18.5, string(ceil(global.continues)));

	draw_set_halign(_prev_halign);
	draw_set_valign(_prev_valign);
	draw_set_colour(_prev_col);

	// preenchimento: verde -> azul -> vermelho do dano (o vermelho fica sempre por cima de tudo)
	var col_green  = make_colour_rgb(8, 211, 66);
	var col_yellow = make_colour_rgb(255, 235, 99);
	var col_red    = make_colour_rgb(198, 32, 16);
	var col_blue   = make_colour_rgb(40, 120, 255);

	var col = (life <= char_life_max() * lb_low) ? col_yellow : col_green;

	// camada de baixo (verde/amarelo): limitada ao tamanho do tubo
	var p_life = min(life, lb_overflow) * lb_px_hp;
	var p_lag  = round(min(lb_lag, lb_overflow) * lb_px_hp);

	// camada azul: o que passa de lb_overflow (o lag ainda conta, para animar a drenagem)
	var p_blue     = max(life   - lb_overflow, 0) * lb_px_hp;
	var p_blue_lag = round(max(lb_lag - lb_overflow, 0) * lb_px_hp);

	// 1) verde/amarelo
	lifebar_fill(_x, _y, 0, p_life, col);

	// 2) azul por cima do verde
	lifebar_fill(_x, _y, 0, p_blue, col_blue, lb_blue_inset);

	// 3) vermelho do dano por cima de tudo
	lifebar_fill(_x, _y, p_life, p_lag, col_red);                         // parte perdida do verde
	lifebar_fill(_x, _y, p_blue, p_blue_lag, col_red, lb_blue_inset);     // parte perdida do azul
}

// Pinta os pixels [_lo, _hi) do miolo, contando de baixo para cima
// _inset = pixels de margem em cada lado (0 = largura total)
function lifebar_fill(_x, _y, _lo, _hi, _col, _inset = 0){
	if(_hi <= _lo) return;
	draw_set_colour(_col);
	// pixel p fica na linha y = _y + 7 - p ; miolo em x = _x+10 .. _x+14
	draw_rectangle(_x + 10 + _inset, _y + 8 - _hi, _x + 14 - _inset, _y + 7 - _lo, false);
	draw_set_colour(c_white);
}
function char_init() {
	global.char = "Zero";
	global.char_intro = obj_player_zero_intro;

	//Zero Status
	global.zero_life_max = 10;
	global.sword_cancel = 1;
	global.lvl4_sword_shot = 1;
	global.zero_armor = 0;
	
	//Status Compartilhados
	global.continues = 2;
}

function char_get() {
	if (global.char == "Zero")
	{
		global.char_intro = obj_player_zero_intro;
	}
}
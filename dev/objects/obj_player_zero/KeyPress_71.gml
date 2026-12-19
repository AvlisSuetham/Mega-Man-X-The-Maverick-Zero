// DEBUG: G alterna entre as armaduras (0 = normal, 1 = black, 2 = nightmare)
if (keyboard_check_pressed(ord("G"))) {
	global.zero_armor = (global.zero_armor + 1) mod 3;
}
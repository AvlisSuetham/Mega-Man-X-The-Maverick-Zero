// Draw (tiros)
if (global.zero_armor == 2) {
	shader_set(sh_zero_nightmare);
	shader_set_uniform_f(shader_get_uniform(sh_zero_nightmare, "u_shot"), 1);   // modo tiro (cinza)
}

draw_self();

if (global.zero_armor == 2) shader_reset();
// Draw (objeto que mostra o Zero)
switch (global.zero_armor) {
	case 1:
		shader_set(sh_zero_black);
		break;
	case 2:
		shader_set(sh_zero_nightmare);
		shader_set_uniform_f(shader_get_uniform(sh_zero_nightmare, "u_shot"), 0);   // modo armadura
		break;
}

draw_self();

if (global.zero_armor != 0) shader_reset();
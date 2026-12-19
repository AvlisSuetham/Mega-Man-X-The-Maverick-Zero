var gw = display_get_gui_width();
var gh = display_get_gui_height();
var sc = gw / camera_get_view_width(view_camera[0]);   // mantém o tamanho do pixel art igual ao do jogo

// sombra preta
draw_sprite_ext(spr_ready_black, 0, gw/2 + 2*sc, gh/2 + 2*sc, sc, sc, 0, c_white, image_alpha * 0.5);

// texto
draw_sprite_ext(sprite_index, image_index, gw/2, gh/2, sc, sc, 0, c_white, image_alpha);
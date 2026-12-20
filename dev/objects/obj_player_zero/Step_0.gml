if(state != zero_state_ladder) event_inherited();
if(global.player_on) buster_charge_update();
lifebar_update();
char_invincible_update();
state();
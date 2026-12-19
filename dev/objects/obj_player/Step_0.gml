if(state != player_state_ladder) event_inherited();
if(global.player_on) buster_charge_update();
lifebar_update();
state();
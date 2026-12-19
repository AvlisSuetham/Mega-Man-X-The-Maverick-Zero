image_alpha += fade_velocity

if image_alpha >= 1
{
  if (dimension_change = true)
  {
	global.dimension = !global.dimension
  }
  room_goto(global.room);	
}
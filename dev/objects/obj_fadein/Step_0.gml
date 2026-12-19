image_alpha -= fade_velocity;
if image_alpha <= 0
{
 instance_destroy(self)
}

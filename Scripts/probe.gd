extends Node2D
class_name Probe

var speed = 1
	
func move_to(pos: Vector2):
	for i in range(speed):
		lerp(position, pos, i)

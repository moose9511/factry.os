extends Node2D

@export var max_zoom: float = 100
@export var min_zoom: float = .15

var dragging: bool = false
var anchor_point: Vector2 = Vector2(0,0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		zoom_at(1, get_viewport().get_mouse_position(), 1.1)
	
func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not dragging and event.pressed:
			dragging = true
			anchor_point = event.position - position
		if dragging and not event.pressed:
			dragging = false

	if event is InputEventMouseMotion and dragging:
		position = event.position - anchor_point
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_at(position, event.position, 1.1)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_at(position, event.position, 0.9)

func zoom_at(pos, mouse_pos, factor):
	#offset += (pos-mouse_pos)/scale
	#position = mouse_pos
	var og_scale = scale
	scale *= factor
	scale = scale.clampf(min_zoom, max_zoom)
	var result
	if scale.x > og_scale.x:
		result = (mouse_pos*(1-abs(scale.x-og_scale.x)))-mouse_pos
	else:
		result = (mouse_pos*(1+abs(scale.x-og_scale.x)))-mouse_pos
	print(scale.x, result, mouse_pos)
	position += result
	#position += pos * (scale.x-1)

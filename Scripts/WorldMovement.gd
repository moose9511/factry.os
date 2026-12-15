extends Sprite2D

@export var max_zoom: float = 100
@export var min_zoom: float = .15

var dragging: bool = false
var anchor_point: Vector2 = Vector2(0,0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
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
	offset += (pos-mouse_pos)/scale
	position = mouse_pos
	scale *= factor
	scale = scale.clampf(min_zoom, max_zoom)
			

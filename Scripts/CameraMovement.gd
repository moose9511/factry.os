extends Control

@export var max_zoom_in: float = 100
@export var zoom_in_fac: float = 1.1
@export var max_zoom_out: float = 0.1
@export var zoom_out_fac: float = 0.9
@export var cam: Camera2D
@export var viewport: SubViewport

var dragging: bool = false
var anchor_point: Vector2 = Vector2.ZERO

func _ready() -> void:
	if cam == null:
		var children := find_children('*', 'Camera2D')
		cam = children.get(0)
	if viewport == null:
		var children := find_children('*', 'SubViewport')
		cam = children.get(0)

func _on_gui_input(event: InputEvent) -> void:
	# handles dragging
	if event is InputEventMouse:
		if dragging:
			cam.position += anchor_point - cam.get_global_mouse_position()
	
	if event is InputEventMouseButton:
		# handle zooming
		var mouse_pos := cam.get_global_mouse_position()
		var rel_pos = mouse_pos - cam.position
		var zoom: float = 1
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			rel_pos *= 1 - abs(zoom_in_fac-1)
			zoom = zoom_in_fac
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			rel_pos *= 1 + abs(zoom_out_fac-1)
			zoom = zoom_out_fac
		cam.zoom = clamp(cam.zoom * zoom, Vector2(max_zoom_out, max_zoom_out), Vector2(max_zoom_in, max_zoom_in))
		cam.position = mouse_pos - rel_pos
		
		# handle dragging input
		if not dragging and event.button_index == MOUSE_BUTTON_RIGHT:
			dragging = true
			anchor_point = mouse_pos
		if dragging and not event.pressed:
			dragging = false

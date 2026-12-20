extends Control

@export var zoom_in_fac: float = 1.1
@export var zoom_out_fac: float = 0.9
@export var cam: Camera2D
@export var viewport: SubViewport
@onready var hub: Node2D = $SubViewport/hub

var dragging: bool = false
var anchor_point: Vector2 = Vector2.ZERO

func _ready() -> void:
	if cam == null:
		var children := find_children('*', 'Camera2D')
		cam = children.get(0)
	if viewport == null:
		var children := find_children('*', 'SubViewport')
		cam = children.get(0)

func _input(event: InputEvent) -> void:
	var mouse_pos := hub.get_global_mouse_position()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not dragging and event.pressed:
			dragging = true
			
			anchor_point = mouse_pos
			#anchor_point = hub.get_global_mouse_position() - cam.position
		if dragging and not event.pressed:
			dragging = false

	if event is InputEventMouseMotion and dragging:
		await get_tree().process_frame
		cam.position = anchor_point - mouse_pos
		print(anchor_point, mouse_pos, cam.position)
		
func _on_gui_input(event: InputEvent) -> void:
	# zoom at mouse
	if event is InputEventMouseButton:
		var mouse_pos := hub.get_global_mouse_position()
		var rel_pos = mouse_pos - cam.position
		
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			rel_pos *= 1 - abs(zoom_in_fac-1)
			cam.zoom *= zoom_in_fac
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			rel_pos *= 1 + abs(zoom_out_fac-1)
			cam.zoom *= zoom_out_fac
		cam.position = mouse_pos - rel_pos

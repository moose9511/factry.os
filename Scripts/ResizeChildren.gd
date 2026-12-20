@tool

class_name ResizeChildren

extends Control

@export var node_size: Vector2:
	set(value):
		node_size = value
		resize_children()

@export var affected_controls: Array[Control] = []
@export var viewport: SubViewport
@export var enabled: bool = true

func _ready() -> void:
	resize_children()

func resize_children():
	for i in range(len(affected_controls)):
		affected_controls[i].size = node_size
	if viewport != null:
		viewport.size = node_size

func _on_resized() -> void:
	resize_children()

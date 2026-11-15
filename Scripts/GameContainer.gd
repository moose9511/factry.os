extends PanelContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draw_rect(Rect2(0,0,size.x,size.y), Color.WHITE, true, 10)
	draw_rect(Rect2(1.0, 1.0, 3.0, 3.0), Color.GREEN)

func _process(delta: float) -> void:
	draw_rect(Rect2(0,0,size.x,size.y), Color.WHITE, true, 10)
	draw_rect(Rect2(1.0, 1.0, 3.0, 3.0), Color.GREEN)

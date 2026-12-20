@tool
extends Control

@export var enabled: bool = true
@export_enum('Top Left', 'Top Right', 'Bottom Left', 'Bottom Right', 'Top Center',
'Left Center', 'Right Center', 'Bottom Center', 'Center') var position_anchor: String:
	set(value):
		position_anchor = value
		set_position_anchor()
					
var multx: float
var multy: float
	
func set_position_anchor():
	multx = 0
	multy = 0
	match position_anchor:
		'Top Left':
			pass
		'Top Right':
			multx = -1
		'Bottom Left':
			multy = -1
		'Bottom Right':
			multy = -1
			multx = -1
		'Top Center':
			multx = -0.5
		'Left Center':
			multy = -0.5
		'Right Center':
			multx = -1
			multy = -0.5
		'Bottom Center':
			multx = -0.5
			multy = -1
		'Center':
			multx = -0.5
			multy = -0.5
			
	position.x = size.x * multx
	position.y = size.y * multy
 

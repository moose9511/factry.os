extends Control

@export var buffer: TextEdit
@export var scroll: ScrollContainer
var working_dir: String = 'F:\\factry> '

@export var history_size: int = 15
var command_history: Array = []
var history_index: int = -1
var input_row: int = 0
var input_col: int = 0
var allow_user_input = true
var always_allowed_inputs = ['ui_text_scroll_up','ui_text_scroll_down','ui_text_scroll_up.macos','ui_text_scroll_down.macos']

func _ready() -> void:
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	buffer.set_text(working_dir)
	reset_input_pos()
	
func enter_command(input: String):
	var commands: PackedStringArray = input.to_lower().strip_edges().split(' ', false)
	
	append_command_history(input)
	history_index = -1
	
	await get_tree().process_frame
	await execute_commands(commands)

func execute_commands(argv: PackedStringArray) -> void:
	if len(argv) == 0:
		buffer.text += working_dir
		reset_input_pos()
		set_caret_back()
		return
	match argv[0]:
		'cls':
			buffer.text = ''
		'probe':
			write('searching...')
			await wait(1)
			write('1 probe found, connecting...')
			await wait(1.3)
			write('probe1 succesfully connected')
		'home':
			pass
		_:
			write('unrecognized command, \"'+argv[0]+'\".')
	
	buffer.text += working_dir
	reset_input_pos()
	set_caret_back()

func append_command_history(command: String):
	if (len(command_history) == 0 or command_history.back() != command) and command.strip_edges() != '':
		command_history.push_back(command)
	for i in range(0, len(command_history) - history_size):
		command_history.pop_front()

func write(data: String, new_line: bool = true):
	var s = ''
	if new_line:
		s = '\n'
	buffer.text += data + s
	set_caret_back()

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _on_gui_input(event: InputEvent) -> void:
	# handle pressing Enter
	if event.is_action_pressed('ui_text_submit'):
		accept_event()
		var input = buffer.text.substr(editable_idx())
		allow_user_input = false
		buffer.text += '\n'
		await enter_command(input)
		allow_user_input = true

	# stop event if user clicks mouse, or user input is disabled while always letting the user do certain events
	var is_scroll = false
	for input in always_allowed_inputs:
		if (event is InputEventMouseButton and 
		   (event.button_index == MOUSE_BUTTON_WHEEL_DOWN or event.button_index == MOUSE_BUTTON_WHEEL_UP)):
			is_scroll = true
	if not is_scroll and (event is InputEventMouse or not allow_user_input):
		accept_event()
		return
	
	# stop user from deleting already printed text
	if event.is_action('ui_text_backspace'):
		var row = buffer.get_caret_line()
		var col = buffer.get_caret_column()
		if editable_idx(row, col) <= editable_idx():
			accept_event()
	
	# change look of insert mode caret
	if event.is_action_pressed('ui_text_toggle_insert_mode'):
		accept_event()
		if buffer.is_overtype_mode_enabled():
			buffer.set_overtype_mode_enabled(false)
			await get_tree().process_frame
			buffer.add_theme_constant_override('caret_width', 12)
		else:
			buffer.set_overtype_mode_enabled(true)
			await get_tree().process_frame
			buffer.add_theme_constant_override('caret_width', 4)
	
	# handle command history
	if event.is_action_pressed('ui_up'):
		print(command_history)
		if len(command_history) > 0:
			if history_index == -1:
				buffer.text = buffer.text.substr(0, editable_idx()) + command_history.back()
				history_index = len(command_history) - 1
				set_caret_back()
			elif history_index != 0:
				buffer.text = buffer.text.substr(0, editable_idx()) + command_history[history_index-1]
				history_index -= 1
				set_caret_back()
		accept_event()
	elif event.is_action_pressed('ui_down'):
		if len(command_history) > 0 and history_index != -1:
			if history_index < len(command_history) - 1:
				buffer.text = buffer.text.substr(0, editable_idx()) + command_history[history_index + 1]
				history_index += 1
				set_caret_back()
		accept_event()

func editable_idx(row = input_row, col = input_col) -> int:
	var idx = 0
	for i in range(row):
		idx += len(buffer.get_line(i))+1
	idx += col
	return idx

func reset_input_pos():
	input_row = buffer.get_line_count()-1
	input_col = len(buffer.get_line(input_row))

func set_caret_back():
	buffer.set_caret_line(buffer.get_line_count())
	buffer.set_caret_column(len(buffer.get_line(buffer.get_caret_line())))

func _on_input_text_changed() -> void:
	await get_tree().process_frame
	scroll.scroll_vertical = scroll.get_v_scroll_bar().max_value

func _on_buffer_caret_changed() -> void:
	var row = buffer.get_caret_line()
	var col = buffer.get_caret_column()
	if editable_idx(row, col) < editable_idx():
		buffer.set_caret_line(input_row)
		buffer.set_caret_column(input_col)

func _on_panel_container_mouse_entered() -> void:
	buffer.grab_focus()

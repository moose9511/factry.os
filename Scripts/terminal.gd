extends Control

@export var input_buffer: TextEdit
@export var output_buffer: RichTextLabel
@export var working_dir_label: Label
@export var scroll: ScrollContainer
var working_dir: String = 'F:\\factry> '

@export var history_size: int = 15
var command_history: Array
var history_index: int = -1

func _ready() -> void:
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	
func enter_command(input: String):
	# write the command entered by user
	write(working_dir_label.text+input_buffer.text.strip_escapes(), output_buffer.get_line_count() != 1)
	var commands: PackedStringArray = input.to_lower().strip_edges().split(' ', false)
	await get_tree().process_frame
	working_dir_label.text = ''
	
	# add command to history and reset index
	append_command_history(input)
	history_index = -1
	
	# handles command execution
	await execute_commands(commands)
	working_dir_label.text = working_dir
	# scrolls to bottom
	await get_tree().process_frame
	scroll.ensure_control_visible(input_buffer)

func execute_commands(argv: PackedStringArray) -> void:
	if len(argv) == 0:
		return
	match argv[0]:
		'cls':
			output_buffer.text = ''
			command_history = []
		'probe':
			write('searching...')
			await wait(1)
			write('no probes found')
			await wait(0.1)
		_:
			write('unrecognized command, \"'+argv[0]+'\".')

func append_command_history(command):
	command_history.push_back(command)
	for i in range(0, len(command_history) - history_size):
		command_history.pop_front()

func write(data: String, new_line: bool = true):
	var s = ''
	if new_line: 
		s = '\n'
	output_buffer.add_text(s+data)

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed('ui_text_submit'):
		var input = input_buffer.text
		enter_command(input)
		input_buffer.text = ''
		accept_event()
	if event.is_action_pressed('ui_up'):
		if len(command_history) > 0:
			if history_index == -1:
				input_buffer.text = command_history.back()
				history_index = len(command_history) - 1
				set_caret_back()
			elif history_index != 0:
				input_buffer.text = command_history[history_index-1]
				history_index -= 1
				set_caret_back()
		accept_event()
	if event.is_action_pressed('ui_down'):
		if len(command_history) > 0 and history_index != -1:
			if history_index < len(command_history) - 1:
				input_buffer.text = command_history[history_index + 1]
				history_index += 1
				set_caret_back()
		accept_event()

func set_caret_back():
	input_buffer.set_caret_column(len(input_buffer.get_line(input_buffer.get_caret_line())))

# removes new line character after user presses enter
func _on_input_text_changed() -> void:
	await get_tree().process_frame
	scroll.ensure_control_visible(input_buffer)

func _on_input_text_set() -> void:
	_on_input_text_changed()

func _on_panel_container_mouse_entered(name: String) -> void:
	print(name)
	input_buffer.grab_focus()

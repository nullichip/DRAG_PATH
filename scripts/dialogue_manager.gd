extends CanvasLayer

signal dialogue_finished

@onready var left_portrait: TextureRect = $LeftPortrait
@onready var right_portrait: TextureRect = $RightPortrait
@onready var name_label: Label = $DialoguePanel/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: RichTextLabel = $DialoguePanel/MarginContainer/VBoxContainer/TextLabel

var current_lines: Array[DialogueLine] = []
var current_index: int = 0
var is_active: bool = false
var is_typing: bool = false
var type_tween: Tween

func _ready() -> void:
	hide()

# Call this from ANY scene or interactive object!
func start_dialogue(lines: Array[DialogueLine]) -> void:
	if lines.is_empty():
		return
	current_lines = lines
	current_index = 0
	is_active = true
	show()
	_show_current_line()

# Clicking to advance the dialogue
func _input(event: InputEvent) -> void:
	if not is_active:
		return

	var clicked = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	var pressed_accept = event.is_action_pressed("ui_accept")

	if clicked or pressed_accept:
		get_viewport().set_input_as_handled() # Stops the click from hitting things behind the UI
		if is_typing:
			type_tween.kill()
			text_label.visible_ratio = 1.0
			is_typing = false
		else:
			_next_line()

func _show_current_line() -> void:
	var line = current_lines[current_index]
	name_label.text = line.speaker_name
	text_label.text = line.text
	text_label.visible_ratio = 0.0
	is_typing = true
	
	#If speaker is Anonymous
	if line.speaker_name == "":
		name_label.hide()
	else:
		name_label.text = line.speaker_name
		name_label.show()

	# Swap the sprite
	if line.side == "Left":
			if line.portrait: left_portrait.texture = line.portrait
			left_portrait.modulate = Color(1, 1, 1, 1)
			right_portrait.modulate = Color(0.5, 0.5, 0.5, 1)
	elif line.side == "Right":
		if line.portrait: right_portrait.texture = line.portrait
		right_portrait.modulate = Color(1, 1, 1, 1)
		left_portrait.modulate = Color(0.5, 0.5, 0.5, 1)
	else:
		left_portrait.modulate = Color(0.5, 0.5, 0.5, 1)
		right_portrait.modulate = Color(0.5, 0.5, 0.5, 1)

	var duration = max(line.text.length() * 0.07, 0.1)
	type_tween = create_tween()
	type_tween.tween_property(text_label, "visible_ratio", 1.0, duration)
	type_tween.finished.connect(func(): is_typing = false)

func _next_line() -> void:
	current_index += 1
	if current_index < current_lines.size():
		_show_current_line()
	else:
		is_active = false
		hide()
		dialogue_finished.emit()

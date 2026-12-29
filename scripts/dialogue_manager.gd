extends CanvasLayer

signal dialogue_finished

@onready var left_portrait: TextureRect = $LeftPortrait
@onready var right_portrait: TextureRect = $RightPortrait
@onready var name_label: Label = %NameLabel
@onready var text_label: RichTextLabel = %TextLabel
@onready var center_label: RichTextLabel = %CenterTextLabel
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var current_lines: Array[DialogueLine] = []
var current_index: int = 0
var is_active: bool = false
var active_label: RichTextLabel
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
	is_active = false

	# Clear old text
	name_label.text = ""
	text_label.text = ""
	text_label.visible_ratio = 0.0

	# Pre-load the first speaker's portrait BEFORE fading in
	var first_line = lines[0]
	if first_line.side == "Left" and first_line.portrait:
		left_portrait.texture = first_line.portrait
	elif first_line.side == "Right" and first_line.portrait:
		right_portrait.texture = first_line.portrait

	show()
	anim_player.play("fade_in_dialogue")
	await anim_player.animation_finished

	is_active = true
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
			active_label.visible_ratio = 1.0
			is_typing = false
		else:
			_next_line()

func _show_current_line() -> void:
	var line = current_lines[current_index]
	is_typing = true

	if line.is_centered:
		# Hide the bottom box & portraits, show centered blackout text
		$DialoguePanel.hide()
		left_portrait.hide()
		right_portrait.hide()
		center_label.show()
		active_label = center_label
	else:
		# Normal bottom dialogue box
		center_label.hide()
		$DialoguePanel.show()
		left_portrait.show()
		right_portrait.show()
		active_label = text_label
	
	#If speaker is anonymous
	if line.speaker_name == "":
			name_label.get_parent().hide()
			text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	else:
			name_label.text = line.speaker_name
			name_label.get_parent().show()
			text_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	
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
	
	active_label.text = line.text
	active_label.visible_ratio = 0.0

	var duration = max(line.text.length() * 0.05, 0.1)
	type_tween = create_tween()
	type_tween.tween_property(active_label, "visible_ratio", 1.0, duration)
	type_tween.finished.connect(func(): is_typing = false)

func _next_line() -> void:
	current_index += 1
	if current_index < current_lines.size():
		_show_current_line()
	else:
		is_active = false
		anim_player.play("fade_out_dialogue")
		await anim_player.animation_finished
		hide()
		dialogue_finished.emit()

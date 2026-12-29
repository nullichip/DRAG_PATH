extends Node2D

@export var opening_dialogue: Array[DialogueLine] = []
@export var blackout_dialogue: Array[DialogueLine] = []

@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	await TransitionScreen.fade_in_from_black(1.0)
	
	var zoom_tween = create_tween()
	zoom_tween.tween_property(camera, "zoom", Vector2(1.08, 1.08), 8.0).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.5).timeout
	
	DialogueManager.start_dialogue(opening_dialogue)
	await DialogueManager.dialogue_finished
	
	await TransitionScreen.fade_to_black(1.0)
	await get_tree().create_timer(1.0).timeout
	
	DialogueManager.start_dialogue(blackout_dialogue)
	await DialogueManager.dialogue_finished
#	TransitionScreen.transition_to_scene()

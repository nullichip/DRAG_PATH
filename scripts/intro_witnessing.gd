extends Node2D

@export var opening_dialogue: Array[DialogueLine] = []

func _ready() -> void:
	await TransitionScreen.fade_in_from_black(1.0)
	
	DialogueManager.start_dialogue(opening_dialogue)
	await DialogueManager.dialogue_finished
	
	await TransitionScreen.transition_to_scene("res://scenes/sick_sister.tscn")

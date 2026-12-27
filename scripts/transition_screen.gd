extends CanvasLayer

@onready var animation_player = $AnimationPlayer

func transition_to_scene(target_scene_path: String, wait_time: float = 0.5) -> void:
	animation_player.play("fade_to_black")
	await animation_player.animation_finished
	
	if wait_time > 0.0:
		await get_tree().create_timer(wait_time).timeout
	
	get_tree().change_scene_to_file(target_scene_path)
	
	animation_player.play("fade_to_normal")

func fade_in_from_black(wait_time: float = 0.5, fade_duration: float = 1.0) -> void:
	$ColorRect.color = Color(0, 0, 0, 1)
	$ColorRect.modulate = Color(1, 1, 1, 1)
	$ColorRect.show()

	if wait_time > 0.0:
		await get_tree().create_timer(wait_time).timeout

	var tween = create_tween()
	tween.tween_property($ColorRect, "modulate:a", 0.0, fade_duration)
	await tween.finished
	$ColorRect.hide()

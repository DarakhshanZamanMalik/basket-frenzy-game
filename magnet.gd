extends Area2D

const FALL_SPEED = 300.0

func _process(delta):
	# Fall down cleanly like obstacles
	position.y += FALL_SPEED * delta
	if position.y > 900:
		queue_free()

func _on_body_entered(body):
	if body is CharacterBody2D:
		var main_scene = body.get_parent()
		if main_scene and main_scene.has_method("activate_magnet"):
			main_scene.activate_magnet()
		
		call_deferred("queue_free")
		

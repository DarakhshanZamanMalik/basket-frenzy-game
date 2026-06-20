extends Control

signal next_level_pressed
signal play_again_pressed

func _ready():
	# This automatically connects your buttons to the click functions below!
	if has_node("NextLevelButton"):
		$NextLevelButton.pressed.connect(_on_next_level_button_pressed)
	if has_node("PlayAgainButton"):
		$PlayAgainButton.pressed.connect(_on_play_again_button_pressed)
		
	# Start the beautiful button animations automatically when victory screen loads
	start_victory_animations()

func start_victory_animations():
	# --- NEXT LEVEL BUTTON: Glowing Golden Cycle (No Red!) ---
	if has_node("NextLevelButton"):
		var next_btn = $NextLevelButton
		next_btn.scale = Vector2(1.0, 1.0) # Keep size perfectly locked
		
		var gold_tween = create_tween().set_loops()
		var color_normal = Color(1.0, 1.0, 1.0, 1.0)
		var color_gold_glow = Color(1.0, 0.85, 0.3, 1.0) # Warm celebratory gold/yellow
		
		gold_tween.tween_property(next_btn, "modulate", color_gold_glow, 1.2)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		gold_tween.tween_property(next_btn, "modulate", color_normal, 1.2)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# --- PLAY AGAIN BUTTON: Soft Bright/Dim Silver Cycle ---
	if has_node("PlayAgainButton"):
		var play_btn = $PlayAgainButton
		play_btn.scale = Vector2(1.0, 1.0) # Keep size perfectly locked
		
		var soft_tween = create_tween().set_loops()
		var color_bright = Color(1.0, 1.0, 1.0, 1.0)
		var color_dimmed = Color(0.75, 0.75, 0.75, 1.0) # Soft silver/gray tone
		
		soft_tween.tween_property(play_btn, "modulate", color_dimmed, 1.5)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		soft_tween.tween_property(play_btn, "modulate", color_bright, 1.5)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_next_level_button_pressed():
	if has_node("NextLevelButton"):
		$NextLevelButton.modulate = Color(1.0, 1.0, 1.0, 1.0) # Reset tint on click
		
	get_tree().paused = false # Unpause the game world first!
	next_level_pressed.emit()
	hide()

func _on_play_again_button_pressed():
	if has_node("PlayAgainButton"):
		$PlayAgainButton.modulate = Color(1.0, 1.0, 1.0, 1.0) # Reset tint on click
		
	get_tree().paused = false # Unpause the game world first!
	play_again_pressed.emit()
	hide()

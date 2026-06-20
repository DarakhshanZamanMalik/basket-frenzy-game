extends Control

signal try_again_pressed

func _ready():
	# Automatically connect button presses safely
	if has_node("TryAgainButton"):
		$TryAgainButton.pressed.connect(_on_try_again_pressed)
		
	# Start the clean button glow loop when the loss screen pops up
	start_loss_animations()
	
func start_loss_animations():
	if has_node("TryAgainButton"):
		var try_btn = $TryAgainButton
		try_btn.scale = Vector2(1.0, 1.0) # Keep scale locked to prevent shaking
		
		# Create an infinite looping color tween
		var color_tween = create_tween().set_loops()
		
		var color_normal = Color(1.0, 1.0, 1.0, 1.0)
		# A beautiful, clean cyan/blue glow tone (No red!)
		var color_blue_glow = Color(0.4, 0.75, 1.0, 1.0) 
		
		# Smoothly glide colors back and forth over 1.4 seconds per phase
		color_tween.tween_property(try_btn, "modulate", color_blue_glow, 1.4)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		color_tween.tween_property(try_btn, "modulate", color_normal, 1.4)\
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_try_again_pressed():
	if has_node("TryAgainButton"):
		$TryAgainButton.modulate = Color(1.0, 1.0, 1.0, 1.0) # Reset tint instantly on click
		
	get_tree().paused = false
	try_again_pressed.emit()
	hide()

# Cleaned up the empty auto-generated function to keep your script pristine!

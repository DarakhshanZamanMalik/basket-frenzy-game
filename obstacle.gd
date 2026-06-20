extends Area2D

const FALL_SPEED = 300.0
var speed_modifier = 1.0 # Passed down dynamically from main.gd!

func _process(delta):
	# Obstacles drop faster on higher levels too!
	position.y += (FALL_SPEED * speed_modifier) * delta
	
	# Clean up item if it misses the basket and goes off-screen
	if position.y > 900:
		queue_free()

# FIXED: Removed the duplicate collision function from here!
# Your player's DetectionArea handles taking damage safely now.

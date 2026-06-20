extends CharacterBody2D # <-- RESTORED: Your basket moves perfectly again!

const SPEED = 450.0
@onready var screen_width = get_viewport_rect().size.x
var locked_y_position: float = 0.0

# Audio players setup paths
@onready var catch_sound_player = $CatchSoundPlayer
@onready var bomb_sound_player = $BombSoundPlayer
@onready var magnet_sound_player = $MagnetSoundPlayer

func _ready():
	# Save the exact bottom position where main.gd or the editor placed us!
	await get_tree().process_frame
	locked_y_position = position.y
	
	# Connect your new DetectionArea signal cleanly using code
	if has_node("DetectionArea"):
		$DetectionArea.area_entered.connect(_on_area_entered)



func _physics_process(_delta):
	var direction = 0
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var touch_pos = get_viewport().get_mouse_position()
		if touch_pos.x < screen_width / 2:
			direction = -1
		else:
			direction = 1
			
	velocity.x = direction * SPEED
	move_and_slide()
	
	# Keep our X locked inside the screen walls
	position.x = clamp(position.x, 20, screen_width - 20)
	
	# Prevent the basket from drifting up or down during movement frames!
	if locked_y_position != 0.0:
		position.y = locked_y_position

# Handles our item tracking and sounds cleanly!
# Handles our item tracking and sounds cleanly!
func _on_area_entered(area):
	# Prevent dealing with objects that are already dying
	if area.is_queued_for_deletion():
		return

	# 1. IF IT TOUCHES A BOMB / OBSTACLE
	if area.is_in_group("obstacles") or area.name.contains("Obstacle") or area.name.contains("bomb"):
		if is_instance_valid(bomb_sound_player):
			bomb_sound_player.play()
		
		if get_parent().has_method("take_damage"):
			get_parent().take_damage()
		
		area.queue_free() # Delete the obstacle immediately so it can't hit twice!

	# 2. IF IT TOUCHES A MAGNET POWER-UP
	elif area.name.contains("Magnet") or area.name.contains("magnet"):
		if is_instance_valid(magnet_sound_player):
			magnet_sound_player.play()
			
		if get_parent().has_method("activate_magnet"):
			get_parent().activate_magnet()
		area.queue_free()

	# 3. IF IT TOUCHES ANY COIN BALL / DONUT / STAR
	elif area.name.contains("coin_ball") or area.name.contains("Coin") or area.is_in_group("coins") or area.name.contains("star"):
		if is_instance_valid(catch_sound_player):
			catch_sound_player.play()
		
		# LOOK HERE: Robust check for dynamic scoring values
		var amount = 1
		if area.has_method("get_coin_value"):
			amount = area.get_coin_value()
		elif "coin_value" in area:
			amount = area.coin_value
			
		if get_parent().has_method("add_coins"):
			get_parent().add_coins(amount)
			
		area.queue_free() # Delete the ball safely

extends Area2D

const FALL_SPEED = 350.0
var speed_modifier = 2 # Passed down dynamically from main.gd!

var ball_type = "yellow"
var coin_value = 2

# Loading your custom candy textures from your assets folder
var yellow_texture = preload("res://assets/images/candy2.png")
var pink_texture = preload("res://assets/images/candy5.png")
var purple_texture = preload("res://assets/images/candy10.png")

# THE ABSOLUTE FIX: Force the whole object down right when it spawns!
func _ready():
	# Adjust this number lower (like 0.2 or 0.15) if they are still too big!
	self.scale = Vector2(0.3, 0.3)

func _process(delta):
	var main_scene = get_parent()
	
	if main_scene && "is_magnet_active" in main_scene && main_scene.is_magnet_active:
		var player_node = main_scene.get_node_or_null("player")
		if player_node:
			var attraction_speed = 700.0 
			position = position.move_toward(player_node.position, attraction_speed * delta)
	else:
		position.y += (FALL_SPEED * speed_modifier) * delta
	
	if position.y > 1000:
		queue_free()

func set_ball_type(type: String):
	ball_type = type
	
	var sprite = get_node("Sprite2D")
	if not is_instance_valid(sprite):
		return
		
	if ball_type == "yellow":
		sprite.texture = yellow_texture
		sprite.modulate = Color(1, 1, 1)
		coin_value = 2
	elif ball_type == "pink":
		sprite.texture = pink_texture
		sprite.modulate = Color(1, 1, 1)
		coin_value = 5
	elif ball_type == "purple":
		sprite.texture = purple_texture
		sprite.modulate = Color(1, 1, 1)
		coin_value = 10
		
func get_coin_value() -> int:
	return coin_value

extends Node2D

var obstacle_scene = preload("res://obstacle.tscn")
var coin_scene = preload("res://coin_ball.tscn")
var magnet_scene = preload("res://magnet.tscn")

@onready var screen_width = get_viewport_rect().size.x

@onready var lives_label = $Label
@onready var coins_label = $CoinsLabel
@onready var target_label = $TargetLabel
@onready var victory_screen = $VictoryScreen 
@onready var loss_screen = $LossScreen 

var lives = 3
var coins = 0
var is_magnet_active = false

var current_level = 1
var fall_speed_modifier = 1.0
var level_already_won = false 

# File path constant for saving data safely on user devices
const SAVE_PATH = "user://save_game.cfg"

func _ready():
	# 1. LOAD SAVED PROGRESS FIRST
	load_game_progress()
	
	var screen_height = get_viewport_rect().size.y
	if has_node("player"):
		$player.position = Vector2(screen_width / 2, screen_height - 50)
		
	# FORCE HIDE AT START: Keeps menus completely invisible until a win or loss happens!
	if is_instance_valid(victory_screen):
		victory_screen.hide()
		victory_screen.next_level_pressed.connect(_on_next_level_confirmed)
		victory_screen.play_again_pressed.connect(_on_play_again_confirmed)
		
	if is_instance_valid(loss_screen):
		loss_screen.hide() 
		loss_screen.try_again_pressed.connect(_on_try_again_confirmed)
		
	update_lives_display()
	update_coins_display()
	update_target_display()
	
	var magnet_timer = Timer.new()
	magnet_timer.wait_time = 60.0
	magnet_timer.autostart = true
	magnet_timer.timeout.connect(_spawn_magnet)
	add_child(magnet_timer)

# --- SAVE PROGRESS LOGIC ---
func save_game_progress():
	var config = ConfigFile.new()
	config.set_value("Progress", "current_level", current_level)
	config.save(SAVE_PATH)
	print("Game Progress Saved Safely! Level: ", current_level)

# --- LOAD PROGRESS LOGIC ---
func load_game_progress():
	var config = ConfigFile.new()
	var error = config.load(SAVE_PATH)
	
	if error == OK:
		current_level = config.get_value("Progress", "current_level", 1)
		fall_speed_modifier = 1.0 + ((current_level - 1) * 0.05)
		print("Game Progress Loaded Successfully! Level: ", current_level)
	else:
		# If no save file exists yet (first time playing), start fresh at Level 1
		current_level = 1
		fall_speed_modifier = 1.0

func _on_timer_timeout():
	if get_tree().paused or level_already_won:
		return
		
	var random_x = randf_range(50, screen_width - 50)
	
	if randf() < 0.4:
		var obstacle = obstacle_scene.instantiate()
		obstacle.position = Vector2(random_x, -50)
		if "speed_modifier" in obstacle:
			obstacle.speed_modifier = fall_speed_modifier
		add_child(obstacle)
	else:
		var coin_ball = coin_scene.instantiate()
		coin_ball.position = Vector2(random_x, -50)
		if "speed_modifier" in coin_ball:
			coin_ball.speed_modifier = fall_speed_modifier
		add_child(coin_ball)
		
		var roll = randf()
		if roll < 0.15:
			coin_ball.set_ball_type("purple")
		elif roll < 0.45:
			coin_ball.set_ball_type("pink")
		else:
			coin_ball.set_ball_type("yellow")

func _spawn_magnet():
	if get_tree().paused or level_already_won:
		return
	var random_x = randf_range(50, screen_width - 50)
	var magnet = magnet_scene.instantiate()
	magnet.position = Vector2(random_x, -50)
	add_child(magnet)

func activate_magnet():
	if is_magnet_active:
		return
	is_magnet_active = true
	await get_tree().create_timer(15.0).timeout
	is_magnet_active = false

func add_coins(amount: int):
	if level_already_won:
		return
		
	coins += amount
	update_coins_display()
	check_level_progression()

func get_target_for_level(lvl: int) -> int:
	if lvl == 1: return 20
	elif lvl == 2: return 40
	elif lvl == 3: return 60
	else: return 100 + ((lvl - 4) * 30)

func check_level_progression():
	var current_target = get_target_for_level(current_level)
	
	if coins >= current_target and coins > 0 and not level_already_won:
		level_already_won = true 
		get_tree().paused = true 
		
		if is_instance_valid(victory_screen):
			victory_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			victory_screen.show()
			
func _on_next_level_confirmed():
	current_level += 1
	coins = 0 
	level_already_won = false 
	fall_speed_modifier = 1.0 + ((current_level - 1) * 0.05) 
	
	# FIXED: Refill lives back to full for the fresh level layout!
	lives = 3 
	
	# 2. SAVE PROGRESS IMMEDIATELY when they click to go to the next level
	save_game_progress()
	
	_clear_falling_items()
	update_lives_display() 
	update_coins_display()
	update_target_display()
	get_tree().paused = false 

func _on_play_again_confirmed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _clear_falling_items():
	for child in get_children():
		if child.is_in_group("obstacles") or child.name.contains("coin_ball") or child.name.contains("Obstacle") or child.name.contains("Magnet"):
			child.queue_free()

func take_damage():
	if level_already_won:
		return
		
	lives -= 1
	update_lives_display()
	
	if lives <= 0:
		get_tree().paused = true 
		if is_instance_valid(loss_screen):
			loss_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			loss_screen.show() 

func _on_try_again_confirmed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func update_lives_display():
	if is_instance_valid(lives_label):
		lives_label.text = "Lives: " + str(lives)

func update_coins_display():
	if is_instance_valid(coins_label):
		coins_label.text = "Coins: " + str(coins)

func update_target_display():
	if is_instance_valid(target_label):
		var target_goal = get_target_for_level(current_level)
		target_label.text = "Level: " + str(current_level) + "  |  Target: " + str(target_goal) 

# FIXED: Handled the back button routing cleanly!
func _on_back_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")

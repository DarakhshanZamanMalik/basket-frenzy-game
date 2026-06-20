extends Control

@onready var brand_logo = $BrandLogoRect
@onready var game_logo = $GameLogoRect
@onready var play_button = $PlayButton
@onready var quit_button = $QuitButton  # NEW: Reference to your new Quit Button
@onready var balls_container = $BallsContainer

# New separate individual ball paths
@onready var separate_ball_1 = $SeparateBall1
@onready var separate_ball_2 = $SeparateBall2

func _ready():
	# 1. FORCE HIDE menu elements right at launch so only the brand logo shows
	if is_instance_valid(game_logo): game_logo.hide()
	if is_instance_valid(play_button): play_button.hide()
	if is_instance_valid(quit_button): quit_button.hide()  # NEW
	if is_instance_valid(balls_container): balls_container.hide()
	if is_instance_valid(separate_ball_1): separate_ball_1.hide()
	if is_instance_valid(separate_ball_2): separate_ball_2.hide()
	
	# NEW: Connect the quit button click event safely
	if is_instance_valid(quit_button):
		quit_button.pressed.connect(_on_quit_button_pressed)
	
	if is_instance_valid(brand_logo):
		brand_logo.show()
		brand_logo.pivot_offset = brand_logo.get_combined_minimum_size() / 2
		
		var screen_width = get_viewport_rect().size.x
		var center_x = brand_logo.position.x
		
		brand_logo.position.x = screen_width + 100
		
		var brand_tween = create_tween()
		brand_tween.tween_property(brand_logo, "position:x", center_x, 0.8)\
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			
		await get_tree().create_timer(1.7).timeout
		
		var exit_tween = create_tween()
		await exit_tween.tween_property(brand_logo, "position:x", -brand_logo.size.x - 100, 0.5)\
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN).finished
			
		brand_logo.hide()
	
	# 2. Display all your title layout elements beautifully
	if is_instance_valid(game_logo): game_logo.show()
	if is_instance_valid(play_button): play_button.show()
	if is_instance_valid(quit_button): quit_button.show()  # NEW
	if is_instance_valid(balls_container): balls_container.show()
	if is_instance_valid(separate_ball_1): separate_ball_1.show()
	if is_instance_valid(separate_ball_2): separate_ball_2.show()

	# 3. RUN INTRO ANIMATIONS FOR MAIN MENU ITEMS
	animate_menu_elements()

func animate_menu_elements():
	var menu_tween = create_tween().set_parallel(true)
	
	if is_instance_valid(game_logo):
		game_logo.pivot_offset = game_logo.get_combined_minimum_size() / 2
		game_logo.modulate.a = 0.0
		game_logo.scale = Vector2(0.4, 0.4)
		menu_tween.tween_property(game_logo, "modulate:a", 1.0, 0.5)
		menu_tween.tween_property(game_logo, "scale", Vector2(1.0, 1.0), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
	if is_instance_valid(play_button):
		play_button.pivot_offset = play_button.get_combined_minimum_size() / 2
		play_button.modulate.a = 0.0
		play_button.scale = Vector2(0.4, 0.4)
		menu_tween.tween_property(play_button, "modulate:a", 1.0, 0.6)
		menu_tween.tween_property(play_button, "scale", Vector2(1.0, 1.0), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
	# NEW: Drop/Pop animation for the Quit Button too!
	if is_instance_valid(quit_button):
		quit_button.pivot_offset = quit_button.get_combined_minimum_size() / 2
		quit_button.modulate.a = 0.0
		quit_button.scale = Vector2(0.4, 0.4)
		menu_tween.tween_property(quit_button, "modulate:a", 1.0, 0.65)
		menu_tween.tween_property(quit_button, "scale", Vector2(1.0, 1.0), 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
		# Chain transition safely into the looping color glow cycle once layout completes
		menu_tween.chain().tween_callback(start_button_color_pulse)
		
	if is_instance_valid(balls_container):
		var original_y = balls_container.position.y
		balls_container.position.y -= 80
		menu_tween.tween_property(balls_container, "position:y", original_y, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		
	if is_instance_valid(separate_ball_1):
		var b1_original_y = separate_ball_1.position.y
		separate_ball_1.position.y -= 120
		menu_tween.tween_property(separate_ball_1, "position:y", b1_original_y, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		
	if is_instance_valid(separate_ball_2):
		var b2_original_y = separate_ball_2.position.y
		separate_ball_2.position.y -= 150
		menu_tween.tween_property(separate_ball_2, "position:y", b2_original_y, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func start_button_color_pulse():
	if is_instance_valid(play_button):
		play_button.scale = Vector2(1.0, 1.0)
		var color_tween = create_tween().set_loops()
		var color_normal = Color(1.0, 1.0, 1.0, 1.0)
		var color_glow = Color(1.0, 0.85, 0.4, 1.0) # Golden shine
		
		color_tween.tween_property(play_button, "modulate", color_glow, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		color_tween.tween_property(play_button, "modulate", color_normal, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# NEW: Animate the Quit button with a cool cool-toned blue/silver sheen cycle!
	if is_instance_valid(quit_button):
		quit_button.scale = Vector2(1.0, 1.0)
		var quit_tween = create_tween().set_loops()
		var quit_normal = Color(1.0, 1.0, 1.0, 1.0)
		var quit_glow = Color(0.75, 0.85, 1.0, 1.0) # Sleek blue-silver tone (No red!)
		
		quit_tween.tween_property(quit_button, "modulate", quit_glow, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		quit_tween.tween_property(quit_button, "modulate", quit_normal, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_play_button_pressed():
	if is_instance_valid(play_button):
		play_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
		play_button.pivot_offset = play_button.get_combined_minimum_size() / 2
		var click_tween = create_tween()
		await click_tween.tween_property(play_button, "scale", Vector2(0.9, 0.9), 0.1).finished
		
	get_tree().change_scene_to_file("res://main.tscn")

# NEW: The core quit execution code
func _on_quit_button_pressed():
	if is_instance_valid(quit_button):
		quit_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
		quit_button.pivot_offset = quit_button.get_combined_minimum_size() / 2
		
		# Snappy click physical response feedback
		var click_tween = create_tween()
		await click_tween.tween_property(quit_button, "scale", Vector2(0.9, 0.9), 0.1).finished
		
	# Closes the application completely and safely on Android / Desktop!
	get_tree().quit()

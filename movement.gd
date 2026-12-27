extends Node2D # Makes this script inherit from Node2D.
@onready var animated_sprite = $AnimatedSprite2D # Gets the AnimatedSprite2D node.
@onready var area = $Area2D # Gets the Area2D node.
var speed: float = 220.0 # Sets the pet's movement speed.
var direction: Vector2 = Vector2(1, 0.6).normalized() # Sets the initial movement direction.
var screen_size: Vector2 = Vector2.ZERO # Stores the screen dimensions.
var window_size: Vector2 = Vector2(200, 200) # Stores the pet window dimensions.
var idle_timer: float = 0.0 # Tracks how long the pet should remain idle.
var idle_check_timer: float = 0.0 # Tracks when the next idle check happens.
var is_idling: bool = false # Checks whether the pet is resting.
var is_dragging: bool = false # Checks whether the pet is being dragged.
var drag_offset: Vector2 = Vector2.ZERO # Stores the mouse-to-window offset.
var is_angry: bool = false # Checks whether the angry animation is playing.
# Runs once when the pet scene starts.
func _ready():
	get_window().borderless = true # Removes the window borders.
	get_window().always_on_top = true # Keeps the pet window above other windows.
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true) # Enables borderless window mode.
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true) # Keeps the window on top.
	randomize() # Initializes random number generation.
	screen_size = Vector2(DisplayServer.screen_get_size()) # Gets the screen dimensions.
	window_size = Vector2(DisplayServer.window_get_size()) # Gets the actual window dimensions.
	animated_sprite.play("walk") # Starts the walking animation.
	area.input_event.connect(_on_area_input) # Connects mouse input to the input function.
	idle_check_timer = randf_range(2.0, 4.0) # Sets the first random idle check.
# Controls the pet's movement, animations, dragging and idle behavior.
func _physics_process(delta: float) -> void:
	if is_dragging: # Checks whether the pet is being dragged.
		var mouse_pos = Vector2(DisplayServer.mouse_get_position()) # Gets the current mouse position.
		var new_win_pos = mouse_pos - drag_offset # Calculates the new window position.
		DisplayServer.window_set_position(Vector2i(new_win_pos)) # Moves the window with the mouse.
		return # Stops other movement while dragging.
	if is_angry: # Checks whether the pet is angry.
		return # Prevents other animations from interrupting the angry animation.
	if is_idling: # Checks whether the pet is resting.
		idle_timer -= delta # Decreases the idle timer.
		animated_sprite.play("default") # Plays the idle animation.
		if idle_timer <= 0.0: # Checks whether the idle time has ended.
			is_idling = false # Ends the idle state.
			direction.x *= -1 # Reverses the horizontal direction.
			update_facing() # Updates the sprite's facing direction.
			animated_sprite.play("walk") # Starts the walking animation.
		return # Prevents movement while idling.
	idle_check_timer -= delta # Decreases the time until the next idle check.
	if idle_check_timer <= 0.0: # Checks whether it is time to consider resting.
		maybe_idle() # Randomly decides whether the pet should rest.
		idle_check_timer = randf_range(2.0, 4.0) # Sets the next idle check.
		if is_idling: # Checks whether the pet decided to rest.
			return # Stops movement if the pet is resting.
	animated_sprite.play("walk") # Plays the walking animation.
	var window_position = Vector2(DisplayServer.window_get_position()) # Gets the current window position.
	var next_position = window_position + direction * speed * delta # Calculates the next window position.
	var max_x = screen_size.x - window_size.x # Calculates the maximum horizontal window position.
	var max_y = screen_size.y - window_size.y # Calculates the maximum vertical window position.
	if next_position.x <= 0.0 or next_position.x >= max_x: # Checks whether the pet reached a horizontal edge.
		direction.x *= -1 # Reverses horizontal movement.
		next_position.x = clamp(next_position.x, 0.0, max_x) # Keeps the window inside horizontal boundaries.
		update_facing() # Updates the sprite's facing direction.
	if next_position.y <= 0.0 or next_position.y >= max_y: # Checks whether the pet reached a vertical edge.
		direction.y *= -1 # Reverses vertical movement.
		next_position.y = clamp(next_position.y, 0.0, max_y) # Keeps the window inside vertical boundaries.
	DisplayServer.window_set_position(Vector2i(next_position)) # Updates the window position.
# Updates the sprite's horizontal facing direction.
func update_facing():
	if direction.x < 0: # Checks whether the pet is moving left.
		animated_sprite.flip_h = true # Flips the sprite horizontally.
	else: # Runs when the pet is moving right.
		animated_sprite.flip_h = false # Restores the normal sprite direction.
# Randomly decides whether the pet should stop and rest.
func maybe_idle():
	if randf() < 0.65: # Gives the pet a 65% chance of resting.
		is_idling = true # Activates the idle state.
		idle_timer = randf_range(2.0, 4.0) # Chooses a random resting duration.
		animated_sprite.play("default") # Plays the idle animation.
# Detects mouse clicks and handles dragging.
func _on_area_input(_viewport, event, _shape_idx):
	if event is InputEventMouseButton: # Checks whether the event is a mouse button event.
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed: # Checks whether the left mouse button was pressed.
			is_dragging = true # Enables dragging.
			is_angry = true # Activates the angry state.
			is_idling = false # Cancels any ongoing idle state.
			var mouse_pos = Vector2(DisplayServer.mouse_get_position()) # Gets the current mouse position.
			var win_pos = Vector2(DisplayServer.window_get_position()) # Gets the current window position.
			drag_offset = mouse_pos - win_pos # Calculates the offset between the mouse and window.
			animated_sprite.play("angry") # Plays the angry animation.
# Detects when the mouse button is released.
func _input(event):
	if event is InputEventMouseButton: # Checks whether the event is a mouse button event.
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed: # Checks whether the left mouse button was released.
			if is_dragging: # Checks whether the pet was being dragged.
				is_dragging = false # Disables dragging.
				is_angry = false # Ends the angry state.
				idle_check_timer = randf_range(2.0, 4.0) # Resets the idle check timer.
				update_facing() # Restores the correct facing direction.
				animated_sprite.play("walk") # Returns to the walking animation.

# Test scene controller for obstacle spawner
extends Node2D

@onready var spawner: SpawnDirector = $ObstacleSpawner
@onready var debug_ui: CanvasLayer = $DebugUI


func _ready() -> void:
	# Enable debug mode
	GameManager.debug_mode = true

	# Start a new run with a test seed
	GameManager.start_new_run(12345)

	# Connect debug UI to spawner
	if debug_ui and debug_ui.has_method("set_spawn_director"):
		debug_ui.set_spawn_director(spawner)

	# Add some instructions
	print("=== Obstacle Spawner Test ===")
	print("Press F1 to toggle debug mode")
	print("Press F2 to restart with new seed")
	print("Press F3 to add 100 to score")
	print("Press F4 to add 500 to score")
	print("Press F5 to reset score")


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_F1:
				GameManager.toggle_debug_mode()
				print("Debug mode: ", GameManager.debug_mode)
			KEY_F2:
				GameManager.start_new_run()
				print("New run started with seed: ", GameManager.current_seed)
			KEY_F3:
				GameManager.add_score(100)
				print("Score: ", GameManager.current_score)
			KEY_F4:
				GameManager.add_score(500)
				print("Score: ", GameManager.current_score)
			KEY_F5:
				GameManager.reset_score()
				print("Score reset")

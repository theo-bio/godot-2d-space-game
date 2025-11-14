# Unit tests for GameManager
extends Node

var original_seed: int
var original_score: int
var original_speed: float


func _ready() -> void:
	# Save original state
	original_seed = GameManager.current_seed
	original_score = GameManager.current_score
	original_speed = GameManager.current_speed

	print("=== Running GameManager Tests ===")
	test_seeded_run()
	test_score_tracking()
	test_speed_ramp()
	print("=== All GameManager Tests Passed ===")

	# Restore original state
	GameManager.current_seed = original_seed
	GameManager.current_score = original_score
	GameManager.current_speed = original_speed


# Test that seeded runs use the correct seed
func test_seeded_run() -> void:
	GameManager.start_new_run(42)
	assert(GameManager.current_seed == 42, "Seed should be set to 42")
	assert(GameManager.current_score == 0, "Score should reset on new run")
	assert(GameManager.current_speed == GameManager.BASE_SPEED, "Speed should reset on new run")

	print("✓ test_seeded_run passed")


# Test score tracking
func test_score_tracking() -> void:
	GameManager.reset_score()
	assert(GameManager.current_score == 0, "Score should be 0 after reset")

	GameManager.add_score(100)
	assert(GameManager.current_score == 100, "Score should be 100")

	GameManager.add_score(50)
	assert(GameManager.current_score == 150, "Score should be 150")

	print("✓ test_score_tracking passed")


# Test speed ramp increases over time
func test_speed_ramp() -> void:
	GameManager.current_speed = GameManager.BASE_SPEED
	GameManager.run_time = 0.0

	var initial_speed := GameManager.current_speed

	# Simulate 10 seconds
	for i in 10:
		GameManager.update_game_speed(1.0)

	assert(GameManager.current_speed > initial_speed, "Speed should increase over time")
	assert(GameManager.current_speed <= GameManager.MAX_SPEED, "Speed should not exceed max")

	var multiplier := GameManager.get_speed_multiplier()
	assert(multiplier > 1.0, "Speed multiplier should be greater than 1.0")

	print("✓ test_speed_ramp passed")

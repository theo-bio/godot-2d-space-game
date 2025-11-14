# Test script for GameManager functionality
# This script can be attached to a Node in a test scene to verify scoring and persistence
extends Node

# Test flags
var _test_passed := true
var _test_results := []


func _ready() -> void:
	print("\n=== GameManager Test Suite ===\n")

	# Run tests
	test_initial_state()
	test_score_increases()
	test_game_start_reset()
	test_high_score_comparison()
	test_persistence()

	# Print results
	print_test_results()


func test_initial_state() -> void:
	var test_name := "Initial State Test"
	var passed := true

	# Check that score starts at 0
	if GameManager.score != 0.0:
		passed = false
		_test_results.append("[FAIL] %s: Score should start at 0, got %.2f" % [test_name, GameManager.score])

	# Check that game_speed starts at 1.0
	if GameManager.game_speed != 1.0:
		passed = false
		_test_results.append("[FAIL] %s: Game speed should start at 1.0, got %.2f" % [test_name, GameManager.game_speed])

	# Check that high_score is loaded (should be >= 0)
	if GameManager.high_score < 0:
		passed = false
		_test_results.append("[FAIL] %s: High score should be >= 0, got %d" % [test_name, GameManager.high_score])

	if passed:
		_test_results.append("[PASS] %s" % test_name)


func test_score_increases() -> void:
	var test_name := "Score Increases Test"
	var passed := true

	# Start the game
	GameManager.start_game()
	var initial_score := GameManager.score

	# Wait a frame to allow _process to run
	await get_tree().process_frame
	await get_tree().process_frame

	# Check that score has increased
	if GameManager.score <= initial_score:
		passed = false
		_test_results.append("[FAIL] %s: Score should increase over time. Initial: %.2f, Current: %.2f" % [test_name, initial_score, GameManager.score])

	if passed:
		_test_results.append("[PASS] %s (Score increased from %.2f to %.2f)" % [test_name, initial_score, GameManager.score])


func test_game_start_reset() -> void:
	var test_name := "Game Start Reset Test"
	var passed := true

	# Set some non-zero values
	GameManager.score = 100.0
	GameManager.game_speed = 2.0

	# Start the game (should reset)
	GameManager.start_game()

	# Check that values were reset
	if GameManager.score != 0.0:
		passed = false
		_test_results.append("[FAIL] %s: Score should be reset to 0, got %.2f" % [test_name, GameManager.score])

	if GameManager.game_speed != 1.0:
		passed = false
		_test_results.append("[FAIL] %s: Game speed should be reset to 1.0, got %.2f" % [test_name, GameManager.game_speed])

	if passed:
		_test_results.append("[PASS] %s" % test_name)


func test_high_score_comparison() -> void:
	var test_name := "High Score Comparison Test"
	var passed := true

	# Store original high score
	var original_high_score := GameManager.high_score

	# Start game and simulate a score
	GameManager.start_game()
	GameManager.score = float(original_high_score + 100)

	# Trigger game over
	GameManager._on_game_over()

	# Check that high score was updated
	if GameManager.high_score != int(GameManager.score):
		passed = false
		_test_results.append("[FAIL] %s: High score should be updated. Expected: %d, Got: %d" % [test_name, int(GameManager.score), GameManager.high_score])

	if passed:
		_test_results.append("[PASS] %s (High score updated to %d)" % [test_name, GameManager.high_score])


func test_persistence() -> void:
	var test_name := "Persistence Test"
	var passed := true

	# Set a known high score
	var test_score := 12345
	GameManager.high_score = test_score
	GameManager._save_high_score()

	# Create a new config file and load
	var config := ConfigFile.new()
	var error := config.load("user://high_score.cfg")

	if error != OK:
		passed = false
		_test_results.append("[FAIL] %s: Could not load config file (error %d)" % [test_name, error])
	else:
		var loaded_score := config.get_value("game", "high_score", -1)
		if loaded_score != test_score:
			passed = false
			_test_results.append("[FAIL] %s: High score not persisted correctly. Expected: %d, Got: %d" % [test_name, test_score, loaded_score])

	if passed:
		_test_results.append("[PASS] %s (High score %d correctly saved and loaded)" % [test_name, test_score])


func print_test_results() -> void:
	print("\n=== Test Results ===")
	for result in _test_results:
		print(result)

	var passed_count := 0
	var failed_count := 0
	for result in _test_results:
		if result.begins_with("[PASS]"):
			passed_count += 1
		else:
			failed_count += 1

	print("\nTotal: %d tests, %d passed, %d failed" % [_test_results.size(), passed_count, failed_count])
	print("\n===================\n")

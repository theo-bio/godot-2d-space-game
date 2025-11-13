extends Node
## Test script for Background_Parallax scene
## To use: Attach this script to a Node and run the scene with Background_Parallax as a child
## This will simulate score updates and trigger palette cycles for testing

@export var score_increment: int = 100
@export var update_interval: float = 1.0

var _time_since_update: float = 0.0


func _ready() -> void:
	print("BackgroundParallax Test Script Started")
	print("Score will increment by %d every %.1f seconds" % [score_increment, update_interval])
	print("Palette cycle triggers between 700-900 score increments")
	GameManager.reset_score()


func _process(delta: float) -> void:
	_time_since_update += delta

	if _time_since_update >= update_interval:
		_time_since_update = 0.0
		GameManager.add_score(score_increment)
		print("Current Score: %d" % GameManager.score)


## Manual test function to trigger palette cycle immediately
func trigger_test_cycle() -> void:
	Events.palette_cycle_triggered.emit(!GameManager._is_day_palette)
	print("Manual palette cycle triggered")

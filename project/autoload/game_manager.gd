extends Node
## GameManager singleton that tracks game state and score for the runner mode.
## Emits signals for score updates that other systems can react to.

## Current player score
var score: int = 0

## Score threshold for next palette cycle (randomized between 700-900)
var _next_cycle_threshold: int = 0

## Track whether we're in day or night palette
var _is_day_palette: bool = true


func _ready() -> void:
	_randomize_next_threshold()


## Adds to the player's score and emits the score_updated signal
func add_score(amount: int) -> void:
	score += amount
	Events.score_updated.emit(score)
	_check_palette_cycle()


## Sets the score directly (useful for testing or initialization)
func set_score(new_score: int) -> void:
	score = new_score
	Events.score_updated.emit(score)
	_check_palette_cycle()


## Resets the score to 0
func reset_score() -> void:
	score = 0
	_is_day_palette = true
	_randomize_next_threshold()
	Events.score_updated.emit(score)


## Checks if the score has crossed the threshold for a palette cycle
func _check_palette_cycle() -> void:
	if score >= _next_cycle_threshold:
		_trigger_palette_cycle()


## Triggers a palette cycle and randomizes the next threshold
func _trigger_palette_cycle() -> void:
	_is_day_palette = !_is_day_palette
	Events.palette_cycle_triggered.emit(_is_day_palette)
	_randomize_next_threshold()


## Randomizes the next cycle threshold between 700-900 points above current score
func _randomize_next_threshold() -> void:
	_next_cycle_threshold = score + randi_range(700, 900)

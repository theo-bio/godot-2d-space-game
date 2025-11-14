extends Area2D

## Represents an aerial pirate drone obstacle
## (analogous to pterodactyl in Chrome Dinosaur Game)

## Optional vertical oscillation amplitude (0 = disabled)
@export var oscillation_amplitude: float = 0.0

## Oscillation speed (frequency multiplier)
@export var oscillation_speed: float = 2.0

var _time: float = 0.0
var _initial_y: float = 0.0

func _ready():
	_initial_y = position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float):
	if oscillation_amplitude > 0:
		_time += delta * oscillation_speed
		# Sine wave vertical movement
		position.y = _initial_y + sin(_time) * oscillation_amplitude

func _on_body_entered(body: Node2D):
	# This will be handled by the game logic
	# The collision with the player will trigger game over
	pass

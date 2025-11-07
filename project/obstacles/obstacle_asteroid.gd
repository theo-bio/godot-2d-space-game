extends Area2D

## Represents a ground-level asteroid obstacle
## Variants: SINGLE, DOUBLE, TALL (analogous to cacti in Chrome Dinosaur Game)

enum Variant {
	SINGLE,  ## Single asteroid
	DOUBLE,  ## Two asteroids side by side
	TALL     ## Stacked asteroids (vertical)
}

@export var variant: Variant = Variant.SINGLE

func _ready():
	_configure_variant()
	body_entered.connect(_on_body_entered)

func _configure_variant():
	var sprite1 = $Sprite2D
	var sprite2 = $Sprite2D2
	var sprite3 = $Sprite2D3
	var collision = $CollisionShape2D

	# Reset visibility
	sprite1.visible = true
	sprite2.visible = false
	sprite3.visible = false

	match variant:
		Variant.SINGLE:
			# Single asteroid - default configuration
			collision.shape.size = Vector2(40, 40)
			collision.position = Vector2(0, 0)

		Variant.DOUBLE:
			# Two asteroids side by side
			sprite2.visible = true
			collision.shape.size = Vector2(70, 40)
			collision.position = Vector2(12, 0)

		Variant.TALL:
			# Stacked asteroids (vertical)
			sprite3.visible = true
			collision.shape.size = Vector2(40, 70)
			collision.position = Vector2(0, -15)

func _on_body_entered(body: Node2D):
	# This will be handled by the game logic
	# The collision with the player will trigger game over
	pass

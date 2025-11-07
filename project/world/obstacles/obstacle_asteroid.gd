# Asteroid obstacle for endless runner mode.
# Can be configured to different sizes (small, double, tall stack).
class_name ObstacleAsteroid
extends Area2D

enum AsteroidSize {
	SMALL,        # Single small asteroid
	DOUBLE_SMALL, # Two small asteroids stacked
	TALL_STACK    # Tall stack of asteroids
}

var asteroid_size: AsteroidSize = AsteroidSize.SMALL
var is_pooled: bool = false
var move_speed: float = 200.0
var pool_reference: ObstaclePool = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	# Move left at current game speed
	global_position.x -= move_speed * delta

	# Return to pool when off screen (left side)
	if global_position.x < -100:
		return_to_pool()


# Configures the asteroid to a specific size
func configure(size: AsteroidSize, speed: float) -> void:
	asteroid_size = size
	move_speed = speed
	is_pooled = false

	# Update visual representation based on size
	match asteroid_size:
		AsteroidSize.SMALL:
			scale = Vector2(1.0, 1.0)
		AsteroidSize.DOUBLE_SMALL:
			scale = Vector2(1.0, 1.5)
		AsteroidSize.TALL_STACK:
			scale = Vector2(1.0, 2.5)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
		return_to_pool()


func return_to_pool() -> void:
	if is_pooled:
		return

	Events.obstacle_passed.emit("asteroid")

	if pool_reference:
		pool_reference.return_asteroid(self)

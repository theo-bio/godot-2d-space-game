# Pirate drone obstacle for endless runner mode.
# Can be positioned at different air bands (low, mid, high).
class_name ObstacleDrone
extends Area2D

enum DroneHeight {
	LOW,   # Low air band
	MID,   # Mid air band
	HIGH   # High air band
}

var drone_height: DroneHeight = DroneHeight.MID
var is_pooled: bool = false
var move_speed: float = 200.0
var pool_reference: ObstaclePool = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	# Move left at current game speed
	global_position.x -= move_speed * delta

	# Add slight hovering motion
	global_position.y += sin(Time.get_ticks_msec() * 0.003) * 0.5

	# Return to pool when off screen (left side)
	if global_position.x < -100:
		return_to_pool()


# Configures the drone to a specific height and speed
func configure(height: DroneHeight, speed: float) -> void:
	drone_height = height
	move_speed = speed
	is_pooled = false
	scale = Vector2(1.0, 1.0)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
		return_to_pool()


func return_to_pool() -> void:
	if is_pooled:
		return

	Events.obstacle_passed.emit("drone")

	if pool_reference:
		pool_reference.return_drone(self)

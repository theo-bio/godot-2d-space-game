# Obstacle spawner for the endless runner mode.
# Spawns obstacles at regular intervals and removes them when they go off-screen.
extends Node2D

@export var obstacle_scene: PackedScene
@export var spawn_interval: float = 2.0
@export var spawn_distance: float = 800.0
@export var obstacle_speed: float = 200.0

var is_spawning := true
var spawn_timer := 0.0
var active_obstacles: Array[Node2D] = []


func _ready() -> void:
	# Register this spawner with the game manager
	if GameManager:
		GameManager.set_obstacle_spawner(self)


func _process(delta: float) -> void:
	if not is_spawning:
		return

	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_obstacle()

	# Move and cleanup obstacles
	for obstacle in active_obstacles.duplicate():
		if is_instance_valid(obstacle):
			obstacle.global_position.x -= obstacle_speed * delta

			# Remove obstacles that have moved too far left
			if obstacle.global_position.x < -200:
				active_obstacles.erase(obstacle)
				obstacle.queue_free()


func spawn_obstacle() -> void:
	"""Spawn a new obstacle at the right edge of the screen."""
	if not obstacle_scene:
		return

	var obstacle := obstacle_scene.instantiate()
	add_child(obstacle)

	# Spawn at random height
	var spawn_y := randf_range(-300, 300)
	obstacle.global_position = Vector2(spawn_distance, spawn_y)

	active_obstacles.append(obstacle)


func stop_spawning() -> void:
	"""Stop spawning new obstacles."""
	is_spawning = false


func clear_obstacles() -> void:
	"""Remove all active obstacles."""
	for obstacle in active_obstacles:
		if is_instance_valid(obstacle):
			obstacle.queue_free()
	active_obstacles.clear()

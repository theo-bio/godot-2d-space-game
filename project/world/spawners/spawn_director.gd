# Controls procedural obstacle generation with fairness rules and difficulty scaling.
# Uses a seeded RNG for deterministic, reproducible patterns.
class_name SpawnDirector
extends Node2D

# Configuration resource
@export var spawn_config: SpawnConfig

# Spawn position (right edge of screen)
@export var spawn_x_position: float = 1400.0

# Lane positions (1 ground lane + 3 air bands)
const GROUND_LANE_Y: float = 400.0
const AIR_BAND_LOW_Y: float = 320.0
const AIR_BAND_MID_Y: float = 240.0
const AIR_BAND_HIGH_Y: float = 160.0

# Seeded random number generator
var rng: RandomNumberGenerator

# Reference to obstacle pool
var obstacle_pool: ObstaclePool

# Spawning state
var _time_until_next_spawn: float = 0.0
var _last_obstacle_type: SpawnConfig.ObstacleType = SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID
var _previous_was_tall_stack: bool = false

# Debug info
var _next_obstacles: Array[SpawnConfig.ObstacleType] = []


func _ready() -> void:
	# Initialize seeded RNG
	rng = RandomNumberGenerator.new()
	rng.seed = GameManager.current_seed

	# Create obstacle pool
	obstacle_pool = ObstaclePool.new()
	add_child(obstacle_pool)

	# Load default config if not set
	if spawn_config == null:
		spawn_config = load("res://world/spawners/default_spawn_config.tres")

	# Listen for run start to reset seed
	Events.run_started.connect(_on_run_started)
	Events.score_changed.connect(_on_score_changed)

	# Start spawning
	_schedule_next_spawn()


func _process(delta: float) -> void:
	# Update game speed
	GameManager.update_game_speed(delta)

	# Count down to next spawn
	_time_until_next_spawn -= delta

	if _time_until_next_spawn <= 0.0:
		_spawn_obstacle()
		_schedule_next_spawn()


func _on_run_started(seed: int) -> void:
	rng.seed = seed
	_previous_was_tall_stack = false
	_last_obstacle_type = SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID
	obstacle_pool.return_all_to_pool()
	_schedule_next_spawn()


func _on_score_changed(_new_score: int) -> void:
	# Score changes can affect spawn weights (handled in _select_obstacle_type)
	pass


# Schedules the next obstacle spawn based on current game speed
func _schedule_next_spawn() -> void:
	var speed_multiplier := GameManager.get_speed_multiplier()
	var gap_range := spawn_config.get_gap_range(speed_multiplier)

	# Random gap within range
	var gap := rng.randf_range(gap_range.x, gap_range.y)

	# Convert gap distance to time based on current speed
	_time_until_next_spawn = gap / GameManager.current_speed


# Main spawn function that creates obstacles based on weighted selection
func _spawn_obstacle() -> void:
	var obstacle_type := _select_obstacle_type()

	# Apply fairness rules
	if not _is_spawn_allowed(obstacle_type):
		# Fall back to a safe obstacle type
		obstacle_type = SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID

	# Spawn the obstacle
	_create_obstacle(obstacle_type)

	# Update state
	_last_obstacle_type = obstacle_type
	_previous_was_tall_stack = (obstacle_type == SpawnConfig.ObstacleType.TALL_STACK_ASTEROID)


# Selects an obstacle type using weighted random selection
func _select_obstacle_type() -> SpawnConfig.ObstacleType:
	var score := GameManager.current_score
	var speed_multiplier := GameManager.get_speed_multiplier()

	# Get base weights for current score
	var weights := spawn_config.get_spawn_weights_for_score(score)

	# Apply speed-based bias
	weights = spawn_config.apply_speed_bias(weights, speed_multiplier)

	# Weighted random selection
	var total_weight := 0.0
	for weight in weights:
		total_weight += weight

	var random_value := rng.randf() * total_weight
	var cumulative := 0.0

	for i in weights.size():
		cumulative += weights[i]
		if random_value <= cumulative:
			return i as SpawnConfig.ObstacleType

	# Fallback
	return SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID


# Fairness rules check
func _is_spawn_allowed(obstacle_type: SpawnConfig.ObstacleType) -> bool:
	# Rule 1: No two tall stacks back-to-back
	if _previous_was_tall_stack and obstacle_type == SpawnConfig.ObstacleType.TALL_STACK_ASTEROID:
		return false

	# Rule 2: No tall stack + high drone combination (prohibited combo)
	if _last_obstacle_type == SpawnConfig.ObstacleType.TALL_STACK_ASTEROID and obstacle_type == SpawnConfig.ObstacleType.DRONE_HIGH:
		return false
	if _last_obstacle_type == SpawnConfig.ObstacleType.DRONE_HIGH and obstacle_type == SpawnConfig.ObstacleType.TALL_STACK_ASTEROID:
		return false

	return true


# Creates the actual obstacle(s) at the spawn position
func _create_obstacle(obstacle_type: SpawnConfig.ObstacleType) -> void:
	var speed := GameManager.current_speed

	match obstacle_type:
		SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID:
			_spawn_asteroid(ObstacleAsteroid.AsteroidSize.SMALL, GROUND_LANE_Y, speed)

		SpawnConfig.ObstacleType.DOUBLE_SMALL_ASTEROID:
			_spawn_asteroid(ObstacleAsteroid.AsteroidSize.DOUBLE_SMALL, GROUND_LANE_Y, speed)

		SpawnConfig.ObstacleType.TALL_STACK_ASTEROID:
			_spawn_asteroid(ObstacleAsteroid.AsteroidSize.TALL_STACK, GROUND_LANE_Y, speed)

		SpawnConfig.ObstacleType.DRONE_LOW:
			_spawn_drone(ObstacleDrone.DroneHeight.LOW, AIR_BAND_LOW_Y, speed)

		SpawnConfig.ObstacleType.DRONE_MID:
			_spawn_drone(ObstacleDrone.DroneHeight.MID, AIR_BAND_MID_Y, speed)

		SpawnConfig.ObstacleType.DRONE_HIGH:
			_spawn_drone(ObstacleDrone.DroneHeight.HIGH, AIR_BAND_HIGH_Y, speed)

		SpawnConfig.ObstacleType.MIXED_SMALL_ASTEROID_MID_DRONE:
			_spawn_asteroid(ObstacleAsteroid.AsteroidSize.SMALL, GROUND_LANE_Y, speed)
			_spawn_drone(ObstacleDrone.DroneHeight.MID, AIR_BAND_MID_Y, speed)


# Helper to spawn an asteroid from the pool
func _spawn_asteroid(size: ObstacleAsteroid.AsteroidSize, y_pos: float, speed: float) -> void:
	var asteroid := obstacle_pool.get_asteroid()
	asteroid.configure(size, speed)
	asteroid.global_position = Vector2(spawn_x_position, y_pos)


# Helper to spawn a drone from the pool
func _spawn_drone(height: ObstacleDrone.DroneHeight, y_pos: float, speed: float) -> void:
	var drone := obstacle_pool.get_drone()
	drone.configure(height, speed)
	drone.global_position = Vector2(spawn_x_position, y_pos)


# Debug: Get info about upcoming spawns
func get_debug_info() -> Dictionary:
	return {
		"seed": rng.seed,
		"time_until_next": _time_until_next_spawn,
		"active_obstacles": obstacle_pool.get_active_count(),
		"last_type": SpawnConfig.ObstacleType.keys()[_last_obstacle_type],
		"speed": GameManager.current_speed,
		"score": GameManager.current_score
	}

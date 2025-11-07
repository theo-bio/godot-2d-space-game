# Resource for configuring obstacle spawn parameters and difficulty scaling.
# Allows for easy balancing and tuning without modifying code.
class_name SpawnConfig
extends Resource

# Obstacle type definitions
enum ObstacleType {
	SINGLE_SMALL_ASTEROID,
	DOUBLE_SMALL_ASTEROID,
	TALL_STACK_ASTEROID,
	DRONE_LOW,
	DRONE_MID,
	DRONE_HIGH,
	MIXED_SMALL_ASTEROID_MID_DRONE
}

# Spawn weight entry for weighted random selection
class SpawnWeight:
	var obstacle_type: ObstacleType
	var weight: float

	func _init(type: ObstacleType, w: float) -> void:
		obstacle_type = type
		weight = w

# Initial gap between obstacles (pixels)
@export var initial_min_gap: float = 260.0
@export var initial_max_gap: float = 340.0

# Minimum gap at maximum speed (pixels)
@export var min_gap_at_max_speed: float = 180.0

# Score threshold for introducing drones
@export var drone_unlock_score: int = 250

# Spawn weights for different score bands
# Score 0-250: Only asteroids
@export var weights_score_0_250: Array[float] = [
	40.0,  # SINGLE_SMALL_ASTEROID
	30.0,  # DOUBLE_SMALL_ASTEROID
	30.0,  # TALL_STACK_ASTEROID
	0.0,   # DRONE_LOW
	0.0,   # DRONE_MID
	0.0,   # DRONE_HIGH
	0.0    # MIXED_SMALL_ASTEROID_MID_DRONE
]

# Score 250-500: Introduce drones, bias towards simpler patterns
@export var weights_score_250_500: Array[float] = [
	35.0,  # SINGLE_SMALL_ASTEROID
	25.0,  # DOUBLE_SMALL_ASTEROID
	15.0,  # TALL_STACK_ASTEROID
	10.0,  # DRONE_LOW
	10.0,  # DRONE_MID
	5.0,   # DRONE_HIGH
	0.0    # MIXED_SMALL_ASTEROID_MID_DRONE (not yet)
]

# Score 500-1000: More variety, introduce mixed obstacles
@export var weights_score_500_1000: Array[float] = [
	25.0,  # SINGLE_SMALL_ASTEROID
	20.0,  # DOUBLE_SMALL_ASTEROID
	15.0,  # TALL_STACK_ASTEROID
	10.0,  # DRONE_LOW
	15.0,  # DRONE_MID
	5.0,   # DRONE_HIGH
	10.0   # MIXED_SMALL_ASTEROID_MID_DRONE
]

# Score 1000+: Higher difficulty
@export var weights_score_1000_plus: Array[float] = [
	20.0,  # SINGLE_SMALL_ASTEROID
	15.0,  # DOUBLE_SMALL_ASTEROID
	15.0,  # TALL_STACK_ASTEROID
	15.0,  # DRONE_LOW
	15.0,  # DRONE_MID
	10.0,  # DRONE_HIGH
	10.0   # MIXED_SMALL_ASTEROID_MID_DRONE
]

# At higher speeds, bias towards simpler patterns (multipliers)
@export var high_speed_simple_bias: float = 1.5


# Gets the appropriate spawn weights based on current score
func get_spawn_weights_for_score(score: int) -> Array[float]:
	if score < drone_unlock_score:
		return weights_score_0_250
	elif score < 500:
		return weights_score_250_500
	elif score < 1000:
		return weights_score_500_1000
	else:
		return weights_score_1000_plus


# Calculates the gap range based on current game speed
func get_gap_range(speed_multiplier: float) -> Vector2:
	var min_gap := lerp(initial_min_gap, min_gap_at_max_speed, speed_multiplier - 1.0)
	var max_gap := lerp(initial_max_gap, min_gap_at_max_speed + 60.0, speed_multiplier - 1.0)
	return Vector2(min_gap, max_gap)


# Applies speed-based bias to spawn weights (favors simpler obstacles at high speed)
func apply_speed_bias(weights: Array[float], speed_multiplier: float) -> Array[float]:
	if speed_multiplier < 1.5:
		return weights

	var biased_weights := weights.duplicate()
	var bias_factor := min((speed_multiplier - 1.0) * 0.5, 1.0)

	# Increase weight of simpler obstacles
	biased_weights[ObstacleType.SINGLE_SMALL_ASTEROID] *= 1.0 + (high_speed_simple_bias * bias_factor)
	biased_weights[ObstacleType.DOUBLE_SMALL_ASTEROID] *= 1.0 + (high_speed_simple_bias * bias_factor * 0.5)

	# Decrease weight of complex obstacles
	biased_weights[ObstacleType.TALL_STACK_ASTEROID] *= 1.0 - (0.5 * bias_factor)
	biased_weights[ObstacleType.MIXED_SMALL_ASTEROID_MID_DRONE] *= 1.0 - (0.5 * bias_factor)

	return biased_weights

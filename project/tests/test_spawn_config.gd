# Unit tests for SpawnConfig
extends Node

# Test that spawn weights change based on score
func test_score_based_weights() -> void:
	var config := SpawnConfig.new()

	# Test score band 0-250: No drones
	var weights_0 := config.get_spawn_weights_for_score(100)
	assert(weights_0[SpawnConfig.ObstacleType.DRONE_LOW] == 0.0, "Drones should not spawn below score 250")
	assert(weights_0[SpawnConfig.ObstacleType.DRONE_MID] == 0.0, "Drones should not spawn below score 250")
	assert(weights_0[SpawnConfig.ObstacleType.DRONE_HIGH] == 0.0, "Drones should not spawn below score 250")

	# Test score band 250-500: Drones introduced
	var weights_250 := config.get_spawn_weights_for_score(300)
	assert(weights_250[SpawnConfig.ObstacleType.DRONE_LOW] > 0.0, "Drones should spawn at score 250+")

	# Test score band 500-1000: Mixed obstacles introduced
	var weights_500 := config.get_spawn_weights_for_score(600)
	assert(weights_500[SpawnConfig.ObstacleType.MIXED_SMALL_ASTEROID_MID_DRONE] > 0.0, "Mixed obstacles at score 500+")

	print("✓ test_score_based_weights passed")


# Test that gap range decreases with speed
func test_gap_scaling() -> void:
	var config := SpawnConfig.new()

	var gap_1x := config.get_gap_range(1.0)
	var gap_2x := config.get_gap_range(2.0)

	assert(gap_2x.x < gap_1x.x, "Min gap should decrease at higher speed")
	assert(gap_2x.y < gap_1x.y, "Max gap should decrease at higher speed")

	print("✓ test_gap_scaling passed")


# Test speed bias favors simpler obstacles
func test_speed_bias() -> void:
	var config := SpawnConfig.new()

	var base_weights := config.get_spawn_weights_for_score(600)
	var biased_weights := config.apply_speed_bias(base_weights, 2.5)

	var simple_increase := biased_weights[SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID] / base_weights[SpawnConfig.ObstacleType.SINGLE_SMALL_ASTEROID]
	var complex_decrease := biased_weights[SpawnConfig.ObstacleType.TALL_STACK_ASTEROID] / base_weights[SpawnConfig.ObstacleType.TALL_STACK_ASTEROID]

	assert(simple_increase > 1.0, "Simple obstacles should be favored at high speed")
	assert(complex_decrease < 1.0, "Complex obstacles should be reduced at high speed")

	print("✓ test_speed_bias passed")


func _ready() -> void:
	print("=== Running SpawnConfig Tests ===")
	test_score_based_weights()
	test_gap_scaling()
	test_speed_bias()
	print("=== All SpawnConfig Tests Passed ===")

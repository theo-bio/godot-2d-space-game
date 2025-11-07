# Object pool for obstacles to avoid creating/destroying nodes during gameplay.
# Based on the pattern from ObjectRegistry.
class_name ObstaclePool
extends Node

const ASTEROID_SCENE := preload("res://world/obstacles/Obstacle_Asteroid.tscn")
const DRONE_SCENE := preload("res://world/obstacles/Obstacle_Drone.tscn")

# Pool sizes
const INITIAL_ASTEROID_POOL_SIZE := 20
const INITIAL_DRONE_POOL_SIZE := 15

var _asteroid_pool: Array[ObstacleAsteroid] = []
var _drone_pool: Array[ObstacleDrone] = []

var _active_asteroids: Array[ObstacleAsteroid] = []
var _active_drones: Array[ObstacleDrone] = []


func _ready() -> void:
	_initialize_pools()


# Pre-creates obstacle instances for the pool
func _initialize_pools() -> void:
	# Create asteroid pool
	for i in INITIAL_ASTEROID_POOL_SIZE:
		var asteroid := ASTEROID_SCENE.instantiate() as ObstacleAsteroid
		asteroid.is_pooled = true
		asteroid.pool_reference = self
		asteroid.hide()
		add_child(asteroid)
		_asteroid_pool.append(asteroid)

	# Create drone pool
	for i in INITIAL_DRONE_POOL_SIZE:
		var drone := DRONE_SCENE.instantiate() as ObstacleDrone
		drone.is_pooled = true
		drone.pool_reference = self
		drone.hide()
		add_child(drone)
		_drone_pool.append(drone)


# Gets an asteroid from the pool or creates a new one if needed
func get_asteroid() -> ObstacleAsteroid:
	var asteroid: ObstacleAsteroid

	if _asteroid_pool.size() > 0:
		asteroid = _asteroid_pool.pop_back()
	else:
		# Pool exhausted, create new instance
		asteroid = ASTEROID_SCENE.instantiate() as ObstacleAsteroid
		asteroid.pool_reference = self
		add_child(asteroid)

	asteroid.show()
	asteroid.is_pooled = false
	_active_asteroids.append(asteroid)
	return asteroid


# Gets a drone from the pool or creates a new one if needed
func get_drone() -> ObstacleDrone:
	var drone: ObstacleDrone

	if _drone_pool.size() > 0:
		drone = _drone_pool.pop_back()
	else:
		# Pool exhausted, create new instance
		drone = DRONE_SCENE.instantiate() as ObstacleDrone
		drone.pool_reference = self
		add_child(drone)

	drone.show()
	drone.is_pooled = false
	_active_drones.append(drone)
	return drone


# Returns an asteroid to the pool
func return_asteroid(asteroid: ObstacleAsteroid) -> void:
	if asteroid.is_pooled:
		return

	asteroid.is_pooled = true
	asteroid.hide()
	_active_asteroids.erase(asteroid)
	_asteroid_pool.append(asteroid)


# Returns a drone to the pool
func return_drone(drone: ObstacleDrone) -> void:
	if drone.is_pooled:
		return

	drone.is_pooled = true
	drone.hide()
	_active_drones.erase(drone)
	_drone_pool.append(drone)


# Returns all active obstacles to the pool (for cleanup/reset)
func return_all_to_pool() -> void:
	# Return asteroids
	for asteroid in _active_asteroids.duplicate():
		return_asteroid(asteroid)

	# Return drones
	for drone in _active_drones.duplicate():
		return_drone(drone)


# Gets the count of active obstacles
func get_active_count() -> int:
	return _active_asteroids.size() + _active_drones.size()

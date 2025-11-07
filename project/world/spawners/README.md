# Obstacle Spawner System

This directory contains the seeded obstacle generation system for the endless runner mode. The system procedurally generates obstacles with fairness rules and difficulty scaling based on player score and game speed.

## Components

### Core Scripts

- **`spawn_director.gd`** - Main spawning logic controller
  - Uses seeded RNG for deterministic patterns
  - Implements fairness rules
  - Manages spawn timing based on game speed
  - Handles weighted obstacle selection

- **`obstacle_pool.gd`** - Object pooling system
  - Pre-allocates obstacles to avoid runtime instantiation
  - Manages active/inactive obstacle lifecycle
  - Follows pattern from `ObjectRegistry`

- **`spawn_config.gd`** - Configuration resource class
  - Defines obstacle types and spawn weights
  - Configures gap distances and speed curves
  - Externalizes balancing values for easy tuning

### Resources

- **`default_spawn_config.tres`** - Default spawn configuration
  - Spawn weights for different score bands
  - Gap distance configuration
  - Speed-based difficulty scaling parameters

### Scenes

- **`ObstacleSpawner.tscn`** - Main spawner scene
  - Contains SpawnDirector with default config
  - Can be added to any game scene

- **`TestSpawner.tscn`** - Test/debug scene
  - Includes debug UI overlay
  - Keyboard controls for testing

- **`DebugUI.tscn`** - Debug overlay
  - Shows current seed, score, speed
  - Displays spawn timing info
  - Active obstacle count

## Obstacle Types

The system spawns the following predefined obstacle sets:

1. **Single Small Asteroid** - Ground lane, small obstacle
2. **Double Small Asteroid** - Ground lane, stacked asteroids
3. **Tall Stack Asteroid** - Ground lane, very tall obstacle
4. **Drone Low** - Low air band
5. **Drone Mid** - Mid air band
6. **Drone High** - High air band
7. **Mixed Small Asteroid + Mid Drone** - Combined challenge

## Lane System

Obstacles spawn in defined lanes:
- **1 Ground Lane** (y=400) - For asteroids
- **3 Air Bands** - For drones
  - Low (y=320)
  - Mid (y=240)
  - High (y=160)

## Fairness Rules

The spawner implements the following fairness rules to prevent impossible scenarios:

1. **No Back-to-Back Tall Stacks** - At least one medium-sized gap required between tall stack obstacles
2. **No Tall Stack + High Drone Alignment** - This combination is explicitly prohibited to avoid requiring simultaneous max jump and duck
3. **Speed-Based Simplicity Bias** - At higher speeds, simpler obstacle patterns are favored

## Difficulty Scaling

### Score-Based Progression

- **Score 0-250**: Only asteroids spawn
- **Score 250+**: Drones introduced (unlock threshold)
- **Score 500+**: Mixed obstacles appear
- **Score 1000+**: Higher difficulty with more varied patterns

### Speed Ramp

- Base speed: 200 pixels/second
- Max speed: 600 pixels/second
- Increase rate: 5 pixels/second²
- Gap distances decrease proportionally with speed
- Initial gap: 260-340 pixels
- Minimum gap at max speed: 180 pixels

## Seeded Generation

The system uses Godot's `RandomNumberGenerator` with a seed from `GameManager`:
- Ensures reproducible patterns for testing
- Allows "retry with same seed" functionality
- Seed displayed in debug mode

## Debug Features

Enable debug mode with `GameManager.debug_mode = true` or press F1 in test scene:
- Current seed display
- Score and speed tracking
- Active obstacle count
- Next spawn timing
- Last obstacle type

### Test Scene Controls

In `TestSpawner.tscn`:
- **F1** - Toggle debug mode
- **F2** - Restart with new seed
- **F3** - Add 100 score
- **F4** - Add 500 score
- **F5** - Reset score

## Integration

To use the spawner in a game scene:

```gdscript
# Add to your game world scene
var spawner_scene = preload("res://world/spawners/ObstacleSpawner.tscn")
var spawner = spawner_scene.instantiate()
add_child(spawner)

# Start a new run
GameManager.start_new_run()  # Random seed
# or
GameManager.start_new_run(12345)  # Specific seed
```

## Architecture

The spawner follows these architectural patterns:

1. **Singleton Pattern** - `GameManager` is a global autoload singleton
2. **Object Pooling** - Obstacles reused to maintain performance
3. **Resource-Based Configuration** - Balance values externalized to `.tres` files
4. **Event-Driven Communication** - Uses `Events` autoload for decoupled signaling

## Dependencies

- `autoload/events.gd` - Global event bus
- `autoload/game_manager.gd` - Game state singleton
- `world/obstacles/Obstacle_Asteroid.tscn` - Asteroid prefab
- `world/obstacles/Obstacle_Drone.tscn` - Drone prefab

## Performance Considerations

- Object pooling eliminates runtime allocation/deallocation
- Initial pool sizes:
  - Asteroids: 20
  - Drones: 15
- Pool automatically expands if exhausted
- Obstacles returned to pool when off-screen (x < -100)

## Testing

Unit tests available in `project/tests/`:
- `test_spawn_config.gd` - Tests configuration and weight systems
- `test_game_manager.gd` - Tests game state management

Run tests by loading the test scripts in Godot editor.

## Future Enhancements

Potential improvements mentioned in PRD:
- Spawn timeline panel showing next 5 upcoming obstacles
- More complex obstacle patterns
- Power-up spawning integration
- Difficulty curve fine-tuning based on playtesting

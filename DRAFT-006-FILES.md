# DRAFT-006: File Manifest

## New Files Created (18 files)

### Core System Files (5)
1. `project/autoload/game_manager.gd` - Game state singleton with seed, score, and speed management
2. `project/world/spawners/spawn_director.gd` - Main spawning logic with RNG and fairness rules
3. `project/world/spawners/spawn_config.gd` - Configuration resource class for spawn weights
4. `project/world/spawners/obstacle_pool.gd` - Object pooling system for obstacles
5. `project/world/spawners/default_spawn_config.tres` - Default spawn configuration resource

### Obstacle Prefabs (4)
6. `project/world/obstacles/obstacle_asteroid.gd` - Asteroid obstacle script (3 sizes)
7. `project/world/obstacles/Obstacle_Asteroid.tscn` - Asteroid obstacle scene
8. `project/world/obstacles/obstacle_drone.gd` - Drone obstacle script (3 heights)
9. `project/world/obstacles/Obstacle_Drone.tscn` - Drone obstacle scene

### Scene Files (3)
10. `project/world/spawners/ObstacleSpawner.tscn` - Main spawner scene (ready to use)
11. `project/world/spawners/TestSpawner.tscn` - Test scene with debug controls
12. `project/world/spawners/DebugUI.tscn` - Debug overlay UI scene

### Supporting Scripts (2)
13. `project/world/spawners/debug_ui.gd` - Debug UI display logic
14. `project/world/spawners/test_spawner.gd` - Test scene controller

### Test Files (2)
15. `project/tests/test_spawn_config.gd` - Unit tests for SpawnConfig
16. `project/tests/test_game_manager.gd` - Unit tests for GameManager

### Documentation (2)
17. `project/world/spawners/README.md` - Complete system documentation
18. `IMPLEMENTATION_SUMMARY.md` - Implementation overview and architecture

## Modified Files (2)

1. `project/autoload/events.gd` - Added signals:
   - `run_started(seed)`
   - `score_changed(new_score)`
   - `obstacle_passed(obstacle_type)`

2. `project/project.godot` - Added autoload:
   - `GameManager="*res://autoload/game_manager.gd"`

## Directory Structure

```
project/
├── autoload/
│   ├── events.gd (modified)
│   ├── game_manager.gd (new)
│   └── object_registry.gd
├── world/
│   ├── obstacles/ (new directory)
│   │   ├── obstacle_asteroid.gd
│   │   ├── Obstacle_Asteroid.tscn
│   │   ├── obstacle_drone.gd
│   │   └── Obstacle_Drone.tscn
│   └── spawners/
│       ├── spawn_director.gd
│       ├── spawn_config.gd
│       ├── obstacle_pool.gd
│       ├── debug_ui.gd
│       ├── test_spawner.gd
│       ├── default_spawn_config.tres
│       ├── ObstacleSpawner.tscn
│       ├── TestSpawner.tscn
│       ├── DebugUI.tscn
│       └── README.md
├── tests/ (new directory)
│   ├── test_spawn_config.gd
│   └── test_game_manager.gd
└── project.godot (modified)

IMPLEMENTATION_SUMMARY.md (new, root)
DRAFT-006-FILES.md (new, root)
```

## Quick Reference

### Main Entry Point
- **Production**: `project/world/spawners/ObstacleSpawner.tscn`
- **Testing**: `project/world/spawners/TestSpawner.tscn`

### Key Scripts
- **Game State**: `project/autoload/game_manager.gd`
- **Spawn Logic**: `project/world/spawners/spawn_director.gd`
- **Configuration**: `project/world/spawners/spawn_config.gd`
- **Object Pool**: `project/world/spawners/obstacle_pool.gd`

### Resources
- **Default Config**: `project/world/spawners/default_spawn_config.tres`

### Documentation
- **System Docs**: `project/world/spawners/README.md`
- **Implementation**: `IMPLEMENTATION_SUMMARY.md`
- **This File**: `DRAFT-006-FILES.md`

## Line Count Statistics

| Category | Files | Purpose |
|----------|-------|---------|
| Core System | 5 | Main spawning and game state logic |
| Obstacles | 4 | Obstacle prefabs and behavior |
| Scenes | 3 | Spawner and test scenes |
| Supporting | 2 | Debug and test utilities |
| Tests | 2 | Unit tests |
| Documentation | 2 | README and summaries |
| **Total New** | **18** | |
| **Modified** | **2** | Events and project config |

## Integration Points

### Required Dependencies
- `Events` autoload (modified)
- `GameManager` autoload (new)
- Godot 4.3+

### Optional Dependencies
- Debug UI can be disabled by setting `GameManager.debug_mode = false`
- Test scene is standalone and not required for production

### Event Connections
The system emits and listens to these events:
- `Events.run_started(seed)` - Emitted when new run starts
- `Events.score_changed(new_score)` - Emitted when score changes
- `Events.obstacle_passed(obstacle_type)` - Emitted when obstacle goes off-screen

## Usage Example

```gdscript
# Add to your game scene
@onready var spawner = preload("res://world/spawners/ObstacleSpawner.tscn").instantiate()

func _ready():
    add_child(spawner)
    GameManager.start_new_run()  # Start with random seed

    # Optional: Enable debug mode
    GameManager.debug_mode = true
```

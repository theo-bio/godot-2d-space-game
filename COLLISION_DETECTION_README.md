# Collision Detection and Game Over Implementation

## Overview
This implementation adds collision detection for obstacles and instant death/restart functionality for the endless runner game mode.

## Components Implemented

### 1. Physics Layer Setup
- Added "obstacles" as physics layer 6 in `project/project.godot`
- Obstacles are placed on layer 6 (collision_layer = 32)
- Player ship detects collisions with layer 6 (collision_mask includes bit 5)

### 2. Player Death State
- **File**: `project/ships/player/states/dead.gd`
- A new state for the player's state machine
- Disables physics processing and input handling when entered
- Used when player dies from collision or other causes

### 3. Collision Detection
- **Modified**: `project/ships/player/player_ship.gd`
- Added `body_entered` signal connection in `_ready()`
- Added `_on_body_entered()` method to check for obstacle collisions
- Calls `die()` when collision with obstacle layer is detected

### 4. GameManager Singleton
- **File**: `project/autoload/game_manager.gd`
- Manages game state (PLAYING, GAME_OVER)
- Listens for `Events.player_died` signal
- Stops obstacle spawner when player dies
- Handles restart input (Space/Enter) to reload scene
- Triggers camera shake on death via `Events.explosion_occurred`

### 5. Game Over UI
- **Files**:
  - `project/ui/game_over.gd`
  - `project/ui/game_over.tscn`
- Displays "GAME OVER" message
- Shows restart prompt "Press SPACE or ENTER to Retry"
- Fades in smoothly when player dies
- Listens to `Events.player_died` signal

### 6. Example Obstacle Implementation
- **Files**:
  - `project/world/obstacles/obstacle_asteroid.gd`
  - `project/world/obstacles/obstacle_asteroid.tscn`
  - `project/world/obstacles/obstacle_spawner.gd`
- Simple rotating asteroid obstacle on layer 6
- Obstacle spawner that creates obstacles at intervals
- Moves obstacles from right to left
- Can be stopped via `stop_spawning()` method

### 7. Test Scene
- **File**: `project/main/runner_test.tscn`
- Complete test scene demonstrating collision detection
- Includes player, camera, obstacle spawner, and game over UI
- Ready to run for testing

## Audio & Visual Effects

The implementation reuses existing systems:
- **Death SFX**: Explosion sound plays automatically via `ExplosionEffect`
- **Camera Shake**: Triggered by `Events.explosion_occurred` signal emitted by explosion
- **VFX**: Explosion particles and effects already implemented

## Event Flow

1. **Collision Detected**:
   - Player collides with obstacle on layer 6
   - `PlayerShip._on_body_entered()` is called

2. **Death Sequence**:
   - `PlayerShip.die()` is called
   - Explosion effect instantiated (with sound)
   - `Events.player_died` signal emitted
   - `Events.explosion_occurred` emitted (camera shake)

3. **Game Over State**:
   - `GameManager` receives `player_died` signal
   - Game state set to GAME_OVER
   - Obstacle spawner stopped
   - Game Over UI displayed

4. **Restart**:
   - Player presses Space or Enter
   - `GameManager.restart_game()` called
   - Scene reloaded via `get_tree().reload_current_scene()`

## Integration with Runner Mode

To integrate with a runner scene:

1. Set player's collision_mask to include layer 6 (obstacles)
2. Place obstacles on collision_layer 6
3. Add GameOver UI to your CanvasLayer
4. Register obstacle spawner with GameManager:
   ```gdscript
   GameManager.set_obstacle_spawner(obstacle_spawner)
   ```

## Testing

Run the test scene: `res://main/runner_test.tscn`

The player ship will:
- Detect collisions with spawned asteroids
- Trigger explosion and death sequence
- Display game over screen
- Restart on Space/Enter press

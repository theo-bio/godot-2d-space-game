# Obstacles

This directory contains reusable obstacle scenes for the game, inspired by the Chrome Dinosaur Game mechanics.

## Scenes

### Obstacle_Asteroid.tscn
Ground-level asteroid obstacles (analogous to cacti in Chrome Dinosaur Game).

**Variants:**
- `SINGLE`: Single asteroid cluster
- `DOUBLE`: Two asteroids side by side
- `TALL`: Vertically stacked asteroids

**Usage:**
```gdscript
var asteroid = preload("res://obstacles/Obstacle_Asteroid.tscn").instantiate()
asteroid.variant = Obstacle_Asteroid.Variant.DOUBLE
add_child(asteroid)
```

### Obstacle_Drone.tscn
Aerial pirate drone obstacles (analogous to pterodactyls in Chrome Dinosaur Game).

**Features:**
- Optional vertical sine wave movement via `oscillation_amplitude` and `oscillation_speed` exports
- Uses existing pirate ship sprite

**Usage:**
```gdscript
var drone = preload("res://obstacles/Obstacle_Drone.tscn").instantiate()
drone.oscillation_amplitude = 8.0  # ±8 pixels vertical movement
drone.oscillation_speed = 2.0
add_child(drone)
```

## Technical Details

- **Root Node:** Both scenes use `Area2D` for efficient collision detection
- **Collision Shape:** Simple `RectangleShape2D` for performance
- **Collision Layers:** Layer 16, Mask 1 (player detection)
- **Assets:** All sprites sourced from existing project assets (no new art added)
- **Signals:** Both scenes emit `body_entered` signal for collision handling

## Integration

These scenes are designed to be instantiated by the obstacle spawning system (DRAFT-006).

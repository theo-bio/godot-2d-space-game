# Runner Module

This module implements the endless runner game mode for the Harvester game.

## Files

- **PlayerShip.tscn** - The player ship scene with auto-run, jump, and duck mechanics
- **runner_player_ship.gd** - Main player ship script with physics parameters
- **runner_test_scene.tscn** - Test scene with a floor for testing mechanics
- **states/** - State machine states for player behavior
  - **running.gd** - Running state (grounded, moving forward)
  - **jumping.gd** - Jumping state (in air, moving upward with variable height)
  - **ducking.gd** - Ducking state (grounded with reduced hitbox)
  - **fast_falling.gd** - Fast-falling state (in air, falling quickly)

## Controls

- **Space / W / Up Arrow**: Jump (hold for higher jump)
- **S / Down Arrow**: Duck (on ground) or Fast-fall (in air)

## Physics Parameters

All physics parameters are exported in `runner_player_ship.gd` for easy tuning:

- `base_speed`: 240 px/s - Constant horizontal velocity
- `gravity`: 1800 px/s² - Base gravity
- `jump_impulse`: 640 px/s - Initial upward velocity on jump
- `jump_hold_acceleration`: 1600 px/s² - Extra upward acceleration while holding jump
- `jump_hold_max_time`: 0.22 seconds - Maximum time jump can be extended
- `fast_fall_gravity`: 2200 px/s² - Additional downward acceleration during fast-fall

## Features

- **Auto-run**: Ship automatically moves right at constant speed
- **Variable Jump**: Hold jump button for higher jumps (up to 0.22 seconds)
- **Ducking**: Reduces collision hitbox to ~60% on ground
- **Fast-fall**: Press duck in air for rapid descent with extra gravity
- **Thruster VFX**: Visual trail effects during jump and fast-fall
- **State Machine**: Clean state-based architecture using the project's state machine library

## Testing

Run `runner_test_scene.tscn` to test the player mechanics on a simple floor.

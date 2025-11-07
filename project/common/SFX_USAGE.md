# SFX Manager Usage Guide

## Overview

The SFX Manager handles minimalistic, non-looping sound effects for player actions and game events. It listens to global signals from the `Events` autoload and plays appropriate sounds through the "sfx" audio bus.

## Architecture

- **SFXManager.gd**: Script that handles signal connections and sound playback
- **SFXManager.tscn**: Scene with AudioStreamPlayer nodes for each sound effect
- **Audio Bus**: All sounds are routed through the "sfx" bus in `default_bus_layout.tres`

## Integrated Sounds

### 1. Jump Sound
- **Trigger**: `Events.player_jumped.emit()`
- **Sound**: `ui/menus/sounds/ui_select.wav`
- **Description**: A short "bleep" sound for jump actions
- **Volume**: -5dB

### 2. Duck/Fast-Fall Sound
- **Trigger**: `Events.player_ducked.emit()`
- **Sound**: `ships/player/thrust_end.wav`
- **Description**: A "whoosh" sound for ducking or fast-falling
- **Volume**: -5dB

### 3. Death Sound
- **Trigger**: `Events.player_died.emit()`
- **Sound**: `vfx/explosion/explosion_01.wav`
- **Description**: An explosion "pop/zap" sound for player death
- **Volume**: -2dB

## How to Use

### In Your Game Code

To play a sound effect, simply emit the corresponding signal from anywhere in your code:

```gdscript
# When player jumps
Events.player_jumped.emit()

# When player ducks
Events.player_ducked.emit()

# When player dies
Events.player_died.emit()
```

### Testing

A test script is provided at `common/test_sfx.gd` that can be attached to any node to test the sounds:
- Press **J** to test jump sound
- Press **D** to test duck sound
- Press **K** to test death sound

## Integration

The SFXManager is already integrated into:
- `main/game.tscn` - Main game scene
- `main/runner_main.tscn` - Runner game mode scene

## Design Principles

1. **Event-Driven**: Uses the global event bus pattern to decouple sound playback from game logic
2. **Minimalistic**: Simple one-shot sounds that match the game's aesthetic
3. **Non-Looping**: All sounds play once when triggered
4. **Bus Routing**: Properly routed through the "sfx" audio bus for consistent audio mixing

## Notes

- The SFX Manager prevents sounds from overlapping by checking if a sound is already playing before starting a new one (except for death sounds)
- No background music is implemented, keeping the audio design minimal
- All audio assets are reused from the existing project repository

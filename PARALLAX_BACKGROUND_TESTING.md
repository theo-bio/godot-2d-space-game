# Parallax Background Testing Guide

## Overview
The parallax starfield background with day/night cycle has been implemented for the endless runner game mode. This document describes how to test the implementation.

## Components Created

### 1. GameManager Singleton (`project/autoload/game_manager.gd`)
- Tracks player score
- Manages day/night cycle thresholds (randomized between 700-900 points)
- Emits signals for score updates and palette cycles

### 2. Background_Parallax Scene (`project/vfx/background_parallax.tscn`)
- Three-layer parallax scrolling background
- Distant stars (slowest motion)
- Mid-distance stars (medium motion)
- Near stars (fastest motion)
- Smooth horizontal scrolling for endless runner effect

### 3. Background_Parallax Script (`project/vfx/background_parallax.gd`)
- Listens for palette cycle signals
- Smoothly transitions between day and night palettes
- Day palette: Cool light blue nebula with soft white stars
- Night palette: Deep blue space with bright white stars

## Testing Instructions

### Manual Testing in Godot Editor

1. **Open the main game scene**: `project/main/game.tscn`
2. **Run the game** (F5 or play button)
3. **Test score updates** from the console or script:
   ```gdscript
   # In the debugger console or a test script:
   GameManager.add_score(100)  # Add 100 points
   GameManager.score           # Check current score
   ```

4. **Trigger a palette cycle manually**:
   ```gdscript
   Events.palette_cycle_triggered.emit(false)  # Switch to night
   Events.palette_cycle_triggered.emit(true)   # Switch to day
   ```

### Automated Testing

Use the provided test script (`project/vfx/test_background_parallax.gd`):

1. Create a new scene
2. Add a Node as the root
3. Add the `BackgroundParallax` scene as a child
4. Attach the `test_background_parallax.gd` script to the root node
5. Run the scene

The test script will:
- Automatically increment the score every second
- Trigger palette cycles when thresholds are reached
- Print score updates to the console

### Visual Verification Checklist

- [ ] Background scrolls smoothly from right to left
- [ ] Three distinct parallax layers move at different speeds
- [ ] Stars appear at different scales and rotate slowly
- [ ] Color transitions are smooth (2-second tween by default)
- [ ] Day palette: Cool light blue background, soft white stars
- [ ] Night palette: Deep blue background, bright white stars
- [ ] No performance drops (maintains 60 FPS)
- [ ] Palette cycles trigger at 700-900 point intervals

## Configuration Options

The `BackgroundParallax` node exposes these export variables:

- `transition_duration`: Duration of color transition (default: 2.0 seconds)
- `scroll_speed`: Speed of horizontal scrolling (default: 20.0 pixels/second)

To adjust these:
1. Select the `BackgroundParallax` node in the scene tree
2. Modify the values in the Inspector panel
3. Test and adjust as needed

## Performance Notes

The implementation uses:
- GPU particle systems for efficient star rendering
- Parallel tweening for smooth color transitions
- Minimal per-frame calculations
- Local particle coordinates to reduce transform overhead

Expected performance: 60 FPS with no degradation on target hardware.

## Integration with Runner Mode

The background is integrated into `project/main/game.tscn` and will work automatically when:
1. The GameManager tracks score (add points via `GameManager.add_score(amount)`)
2. The score crosses the randomized threshold (700-900 points)
3. The Events system emits the `palette_cycle_triggered` signal

## Troubleshooting

**Background not scrolling:**
- Check that `scroll_speed` is set to a positive value
- Verify the scene is running (not paused)

**No palette transitions:**
- Ensure GameManager is properly autoloaded in project.godot
- Check that Events.palette_cycle_triggered signal is being emitted
- Verify the signal connection in background_parallax.gd

**Performance issues:**
- Reduce particle count in the .tscn file
- Adjust particle lifetime values
- Check visibility_rect settings

**Colors not changing:**
- Verify the modulate property is not overridden elsewhere
- Check tween validity in the debugger
- Ensure star layers are found correctly (debug print _star_layers.size())

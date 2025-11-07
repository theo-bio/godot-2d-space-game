# UI_HUD - Endless Runner Game Mode HUD

## Overview
The `UI_HUD` is a minimal Heads-Up Display for the endless runner game mode. It displays the current score, high score, and game state prompts (start and game over messages).

## Files
- **UI_HUD.tscn** - The main HUD scene
- **UI_HUD.gd** - The HUD controller script
- **UI_HUD_test.tscn** - Test scene for verifying HUD functionality
- **UI_HUD_test.gd** - Test controller script

## Integration

### Adding to a Runner Scene
Instance the `UI_HUD.tscn` scene into your main runner game scene. The HUD will automatically:
1. Connect to the global `Events` bus signals
2. Show the start prompt on initialization
3. Update UI based on game state changes

### Required Signals
The HUD listens to these signals from the `Events` autoload:
- `score_updated(current_score: int)` - Updates the current score display
- `high_score_updated(high_score: int)` - Updates the high score display
- `game_started()` - Hides the start prompt
- `game_over()` - Shows the game over prompt

### Example Usage in GameManager
```gdscript
# In your GameManager or game controller:

# Starting the game
func start_game() -> void:
    current_score = 0
    Events.game_started.emit()
    Events.score_updated.emit(current_score)

# Updating score during gameplay
func add_score(points: int) -> void:
    current_score += points
    Events.score_updated.emit(current_score)

    if current_score > high_score:
        high_score = current_score
        Events.high_score_updated.emit(high_score)

# Ending the game
func end_game() -> void:
    Events.game_over.emit()
```

## UI Elements

### Score Display (Top-Right)
- **Current Score**: Shows the player's current score
- **High Score**: Shows the persistent high score
- Format: `[Current Score]  |  High: [High Score]`

### Game State Prompts (Center)
- **Start Prompt**: "Tap/Press Space to start" - Visible before game begins
- **Game Over Prompt**: "Game Over — Press to Retry" - Visible after collision

## Styling
The HUD uses the `theme_game_ui.tres` theme for consistency with the rest of the game UI. The color palette remains constant and does not change during day/night cycles.

## Testing
Run the `UI_HUD_test.tscn` scene to test the HUD functionality:
- **SPACE**: Start game / Retry after game over
- **UP Arrow**: Increment score by 10
- **DOWN Arrow**: Trigger game over
- **R**: Reset to initial state

## Architecture Notes
- The HUD follows the event-driven architecture pattern
- It does not directly reference or poll game logic nodes
- All updates are driven by signals from the global `Events` bus
- The HUD is a passive view layer that only responds to events

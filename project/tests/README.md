# GameManager Tests

This directory contains tests for the GameManager scoring and persistence system.

## Running Tests

To run the tests:

1. Open the Godot editor
2. Open the scene: `res://tests/test_game_manager.tscn`
3. Run the scene (F6)
4. Check the Output panel for test results

## Test Coverage

The test suite covers:

- **Initial State Test**: Verifies that score, game_speed, and high_score are initialized correctly
- **Score Increases Test**: Confirms that score increases over time when the game is active
- **Game Start Reset Test**: Ensures score and game_speed are reset when a new game starts
- **High Score Comparison Test**: Verifies that high scores are updated correctly when beaten
- **Persistence Test**: Tests that high scores are saved to and loaded from the config file

## Manual Testing

To manually test the scoring system in-game:

1. Launch the game from the main menu
2. Play for a few seconds and observe the score increasing
3. Die or complete the game
4. Check if your high score was saved
5. Start a new game and verify the score resets to 0
6. Try to beat your high score and confirm it updates

## Expected Behavior

- Score should start at 0 when a new game begins
- Score should increase at a rate proportional to game_speed (default: 10 * game_speed per second)
- When the player dies, the final score is compared to the high score
- If the final score is higher, it becomes the new high score and is saved
- High scores are persisted in `user://high_score.cfg`
- The high score is loaded when the game starts

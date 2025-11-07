# Runner State Integration Guide

## Overview

This guide explains how to integrate the runner state with coyote time and jump buffering into the existing PlayerShip scene.

## Prerequisites

- DRAFT-002 completed (player ship with auto-run, variable jump, and fast-fall)
- Godot 4.x engine
- Basic understanding of state machines

## Integration Steps

### 1. Add Runner State to PlayerShip Scene

In the Godot editor:

1. Open `project/ships/player/player_ship.tscn`
2. Navigate to the `StateMachine/Move` node
3. Right-click and select "Add Child Node"
4. Create a new `Node` and name it "Runner"
5. Attach the script `project/ships/player/states/runner.gd` to this node

### 2. Configure State Machine

The state machine should now have a structure like:

```
PlayerShip (CharacterBody2D)
└── StateMachine
    └── Move (State)
        ├── Travel (State)
        ├── Precision (State)
        ├── Dock (State)
        └── Runner (State)  ← New
```

### 3. Set Initial State (Optional)

If you want runner mode to be the default:

1. Select the `StateMachine` node
2. In the Inspector, set `Initial State` to `Move/Runner`

### 4. Add State Transitions

To switch between runner and other modes, you can add transition logic in the parent `Move` state:

```gdscript
# In move.gd
func unhandled_input(event: InputEvent) -> void:
    # ... existing code ...

    # Add runner mode toggle
    if event.is_action_pressed("toggle_runner"):
        if _state_machine.state.name == "Runner":
            _state_machine.transition_to("Move/Travel")
        else:
            _state_machine.transition_to("Move/Runner")
```

Then add the input action to `project.godot`:

```ini
toggle_runner={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_name":"","device":0,"window_id":0,"keycode":82)]
}
```

### 5. Configure Physics

For best results with platformer physics:

1. In the runner state, adjust physics parameters via the Inspector:
   - `Jump Velocity`: -500.0 (negative for upward)
   - `Gravity`: 980.0 (standard gravity)
   - `Fast Fall Multiplier`: 2.0
   - `Auto Run Speed`: 200.0

2. Ensure the PlayerShip has appropriate collision shapes for platformer movement

### 6. Test the Integration

Run the game and test:

1. Character should auto-run forward
2. Press SPACE to jump
3. Walk off a platform and press jump within 80ms (should still jump)
4. Press jump while falling, then land within 120ms (should jump on landing)
5. Release jump early for shorter jump
6. Hold S while airborne to fast fall

## Configuration

### Tuning Time Windows

Adjust these values in the Runner state Inspector:

- **Coyote Time Window**: Default 0.08 (80ms)
  - Increase for easier platforming
  - Decrease for more challenging gameplay

- **Jump Buffer Window**: Default 0.12 (120ms)
  - Increase for more forgiving inputs
  - Decrease for tighter timing requirements

### Tuning Jump Physics

- **Jump Velocity**: Higher magnitude = higher jumps
- **Gravity**: Higher value = faster falling
- **Fast Fall Multiplier**: Higher value = faster fast-fall
- **Jump Release Damping**: Lower value = more control over jump height
- **Auto Run Speed**: Adjust based on level design

## Troubleshooting

### Runner state not responding to inputs

**Check:**
- Input actions `jump` and `fast_fall` are defined in project.godot
- State is properly attached to StateMachine hierarchy
- State machine's initial state is set correctly

### Jump feels wrong

**Try:**
- Adjust `jump_velocity` for height
- Adjust `gravity` for fall speed
- Adjust `jump_release_damping` for variable jump control

### Coyote time too long/short

**Adjust:**
- `coyote_time_window` in Inspector (default: 0.08)
- Test with different values to find sweet spot

### Jump buffering not working

**Check:**
- `jump_buffer_window` is set appropriately (default: 0.12)
- Input is being registered (add debug prints in `_attempt_jump()`)
- Landing detection is working (`ship.is_on_floor()`)

## Advanced: Multiple Runner Modes

You can create variants of the runner state for different game modes:

1. **Easy Mode**: Longer coyote/buffer times
   ```gdscript
   coyote_time_window = 0.15  # 150ms
   jump_buffer_window = 0.20  # 200ms
   ```

2. **Hard Mode**: Shorter coyote/buffer times
   ```gdscript
   coyote_time_window = 0.05  # 50ms
   jump_buffer_window = 0.08  # 80ms
   ```

3. **Speed Run Mode**: Higher auto-run speed
   ```gdscript
   auto_run_speed = 400.0
   ```

## Performance Notes

The runner state is highly optimized:

- Uses simple float timers (no Timer nodes)
- Minimal memory allocations
- All calculations in `_physics_process` are lightweight
- No impact on other game systems

## See Also

- [Runner Mode Documentation](./RUNNER_MODE.md)
- [State Machine Library](../project/libraries/state_machine/)
- [Test Suite](../tests/test_runner_mechanics.gd)

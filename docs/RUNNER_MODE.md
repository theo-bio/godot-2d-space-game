# Runner Mode - Coyote Time and Jump Buffering

## Overview

The Runner Mode introduces platformer-style controls to the game with polished jump mechanics including **coyote time** and **jump buffering**. These features improve game feel and make controls more forgiving and responsive.

## Features

### 1. Coyote Time (80ms)

Allows the player to jump for a brief moment after running off a ledge, even though they're technically airborne.

**How it works:**
- When the player walks off a platform, a grace period timer starts
- The player can still initiate a jump during this 80ms window
- After the timer expires, the jump is no longer available
- Landing on the ground resets the timer

**Benefits:**
- More forgiving platforming
- Feels more responsive and fair
- Players don't feel "cheated" by late jump inputs

### 2. Jump Buffering (120ms)

Registers a jump input made shortly before landing, executing it as soon as the ship touches the ground.

**How it works:**
- When the player presses jump while airborne (and no coyote time is available), the input is buffered
- A buffer timer starts counting down from 120ms
- If the player lands before the timer expires, the jump executes automatically on the first frame of landing
- If the timer expires before landing, the buffered input is lost

**Benefits:**
- More responsive controls
- Players don't need frame-perfect timing
- Reduces frustration from "eaten" inputs

### 3. Variable Jump Height

Allows players to control jump height by how long they hold the jump button.

**How it works:**
- Holding jump gives maximum jump height
- Releasing jump early applies damping to upward velocity
- Results in a shorter jump arc

**Benefits:**
- More precise platforming control
- Allows for different jump heights based on situation

### 4. Fast Fall

Pressing down/duck while airborne increases fall speed.

**How it works:**
- While in air, holding down/duck multiplies gravity by 2x
- Allows quicker return to ground
- Can be combined with jump buffering

**Benefits:**
- Faster, more responsive movement
- Better control over air time
- Can be used strategically

## Configuration

All timing values are configurable as exported variables in `runner.gd`:

```gdscript
@export var coyote_time_window := 0.08  # 80ms - grace period after leaving ground
@export var jump_buffer_window := 0.12  # 120ms - grace period before landing
@export var jump_velocity := -500.0
@export var gravity := 980.0
@export var fast_fall_multiplier := 2.0
@export var jump_release_damping := 0.5
@export var auto_run_speed := 200.0
```

These can be adjusted in the Godot editor for fine-tuning the game feel.

## Input Actions

The following input actions are used:

- `jump` - Spacebar / Gamepad A button
- `fast_fall` - S / Down arrow / Gamepad B button

## Implementation Details

### State Management

The runner state tracks several internal timers and flags:

- `_coyote_timer` - Counts down from `coyote_time_window` after leaving ground
- `_jump_buffer_timer` - Counts down from `jump_buffer_window` after airborne jump input
- `_is_jump_held` - Tracks whether jump button is currently pressed
- `_jump_was_released` - Prevents multiple dampening applications per jump
- `_was_on_floor` - Tracks floor state from previous frame

### Integration with Existing Systems

The runner state extends `PlayerState` and integrates with:

- The existing state machine system in `libraries/state_machine/`
- The `PlayerShip` CharacterBody2D for physics
- The parent `Move` state for velocity management

### Physics Process Flow

1. **Coyote Timer Update**
   - Detect transition from grounded to airborne
   - Start timer when leaving ground
   - Count down while airborne
   - Reset when landing

2. **Jump Buffer Update**
   - Count down buffer timer
   - Check for landing while buffer is active
   - Execute buffered jump if landing occurs

3. **Gravity Application**
   - Apply fast fall multiplier if down is held
   - Apply variable jump damping if jump released
   - Accumulate velocity

4. **Movement Application**
   - Set auto-run horizontal velocity
   - Apply vertical velocity
   - Use `move_and_slide()` for physics
   - Update velocity from physics engine

## Testing

### Manual Test Scenarios

1. **Coyote Time Test**
   - Walk off a platform without jumping
   - Press jump within 80ms of leaving the edge
   - Expected: Jump should execute successfully

2. **Jump Buffer Test**
   - Jump into the air
   - Press jump again while falling
   - Land within 120ms
   - Expected: Second jump should execute immediately upon landing

3. **Variable Jump Test**
   - Press and hold jump button
   - Note the maximum jump height
   - Try again but release jump button early
   - Expected: Jump should be noticeably shorter

4. **Fast Fall Test**
   - Jump into the air
   - Hold down/duck button while falling
   - Expected: Should fall faster than normal

5. **Integration Test**
   - Try combining features (e.g., coyote time jump + variable height)
   - Expected: All features should work together seamlessly

### Automated Tests

Run the test suite in `tests/test_runner_mechanics.gd` to verify:
- Correct timing constants (80ms, 120ms)
- Proper configuration of exported variables
- Integration with the state machine

## Performance Considerations

- All timer updates use simple float arithmetic (very low overhead)
- No additional allocations during gameplay
- Timers are only active when needed
- Implementation adds minimal performance cost

## Future Enhancements

Possible improvements for future iterations:

1. **Adjustable Time Windows**
   - Add difficulty settings that adjust coyote/buffer times
   - Easy mode: longer windows
   - Hard mode: shorter windows

2. **Visual Feedback**
   - Particle effects when coyote time is used
   - UI indicator showing buffered jump

3. **Audio Feedback**
   - Different sound for coyote time jumps
   - Audio cue for buffered jump execution

4. **Analytics**
   - Track how often players use coyote time
   - Measure jump buffer utilization
   - Use data to tune timing values

## References

- Task: DRAFT-003 (Add polish to player controls)
- Dependency: DRAFT-002 (Player ship with auto-run, variable jump, and duck/fast-fall)
- State Machine Library: `project/libraries/state_machine/`
- Implementation: `project/ships/player/states/runner.gd`

# Test script for the runner state.
# This demonstrates how coyote time and jump buffering work.
extends Node

# This is a test/demonstration script showing how the runner state handles:
# 1. Coyote Time (80ms): Player can jump shortly after walking off a ledge
# 2. Jump Buffering (120ms): Jump input just before landing executes on landing
# 3. Variable Jump: Release jump early for shorter jump
# 4. Fast Fall: Hold down/duck to fall faster

func _ready() -> void:
	print("Runner State Test Information:")
	print("==============================")
	print("Controls:")
	print("  - SPACE/Gamepad A: Jump")
	print("  - S/Down: Fast Fall (while in air)")
	print("")
	print("Features:")
	print("  - Coyote Time: 80ms grace period after leaving ground")
	print("  - Jump Buffering: 120ms grace period before landing")
	print("  - Variable Jump: Release jump early for shorter arc")
	print("  - Fast Fall: Hold down to fall 2x faster")
	print("")
	print("Test Scenarios:")
	print("  1. Walk off a platform and press jump within 80ms - should still jump")
	print("  2. Press jump while falling, then land within 120ms - jump executes on landing")
	print("  3. Hold jump for full height, or release early for shorter jump")
	print("  4. Hold down while in air to fall faster")

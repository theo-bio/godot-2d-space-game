# Game Over UI for the endless runner mode.
# Displays the game over message and prompts the player to restart.
extends Control

@onready var label: Label = $CenterContainer/VBoxContainer/GameOverLabel
@onready var restart_label: Label = $CenterContainer/VBoxContainer/RestartLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	hide()
	Events.player_died.connect(_on_player_died)


func _on_player_died() -> void:
	"""Show the game over screen when the player dies."""
	show()
	if animation_player:
		animation_player.play("fade_in")

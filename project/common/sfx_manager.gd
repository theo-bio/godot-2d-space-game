## Manages one-shot sound effects for player actions and game events.
##
## This manager listens to global signals from the Events autoload singleton
## and plays the appropriate sound effects through the "sfx" audio bus.
## Designed for minimalistic, non-looping sound effects.
extends Node

@onready var jump_player: AudioStreamPlayer = $JumpPlayer
@onready var duck_player: AudioStreamPlayer = $DuckPlayer
@onready var death_player: AudioStreamPlayer = $DeathPlayer


func _ready() -> void:
	# Connect to global event signals
	Events.player_jumped.connect(_on_player_jumped)
	Events.player_ducked.connect(_on_player_ducked)
	Events.player_died.connect(_on_player_died)


func _on_player_jumped() -> void:
	# Play jump sound effect (bleep/UI beep)
	if jump_player and not jump_player.playing:
		jump_player.play()


func _on_player_ducked() -> void:
	# Play duck/fast-fall sound effect (whoosh)
	if duck_player and not duck_player.playing:
		duck_player.play()


func _on_player_died() -> void:
	# Play death sound effect (pop/zap)
	if death_player:
		death_player.play()

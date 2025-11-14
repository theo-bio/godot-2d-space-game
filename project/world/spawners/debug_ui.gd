# Debug UI overlay for displaying spawn system information
extends CanvasLayer

@onready var info_label: Label = $Panel/VBoxContainer/InfoLabel
@onready var seed_label: Label = $Panel/VBoxContainer/SeedLabel
@onready var score_label: Label = $Panel/VBoxContainer/ScoreLabel
@onready var speed_label: Label = $Panel/VBoxContainer/SpeedLabel
@onready var active_label: Label = $Panel/VBoxContainer/ActiveLabel

var spawn_director: SpawnDirector = null


func _ready() -> void:
	visible = GameManager.debug_mode


func _process(_delta: float) -> void:
	if not GameManager.debug_mode:
		visible = false
		return

	visible = true
	_update_labels()


func set_spawn_director(director: SpawnDirector) -> void:
	spawn_director = director


func _update_labels() -> void:
	seed_label.text = "Seed: %d" % GameManager.current_seed
	score_label.text = "Score: %d" % GameManager.current_score
	speed_label.text = "Speed: %.1f (x%.2f)" % [GameManager.current_speed, GameManager.get_speed_multiplier()]

	if spawn_director:
		var debug_info := spawn_director.get_debug_info()
		active_label.text = "Active Obstacles: %d" % debug_info.active_obstacles
		info_label.text = "Last Type: %s\nNext in: %.2fs" % [debug_info.last_type, debug_info.time_until_next]

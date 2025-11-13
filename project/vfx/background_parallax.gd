extends ParallaxBackground
## Multi-layer parallax background with day/night palette cycling
## Listens to score updates and smoothly transitions between palette themes

## Day palette colors (cool nebula theme)
const DAY_COLOR := Color(0.8, 0.9, 1.0, 1.0)  # Cool light blue
const DAY_STAR_COLOR := Color(0.95, 0.95, 1.0, 0.8)  # Soft white stars

## Night palette colors (deep space with bright stars theme)
const NIGHT_COLOR := Color(0.15, 0.2, 0.35, 1.0)  # Deep blue
const NIGHT_STAR_COLOR := Color(1.0, 1.0, 1.0, 1.0)  # Bright white stars

## Duration of palette transition in seconds
@export var transition_duration: float = 2.0

## Speed multiplier for parallax scrolling
@export var scroll_speed: float = 20.0

## References to star particle systems in different layers
var _star_layers: Array[GPUParticles2D] = []

## Current palette state
var _is_day: bool = true

## Tween for smooth color transitions
var _color_tween: Tween = null


func _ready() -> void:
	# Connect to the palette cycle signal
	Events.palette_cycle_triggered.connect(_on_palette_cycle_triggered)

	# Find all star particle systems in parallax layers
	_find_star_layers()

	# Initialize with day palette
	_apply_palette_immediate(true)


func _process(delta: float) -> void:
	# Scroll the background to the left for endless runner effect
	scroll_offset.x -= scroll_speed * delta


## Finds all GPUParticles2D nodes in child ParallaxLayers
func _find_star_layers() -> void:
	_star_layers.clear()
	for child in get_children():
		if child is ParallaxLayer:
			for node in child.get_children():
				if node is GPUParticles2D:
					_star_layers.append(node)


## Called when the palette cycle is triggered
func _on_palette_cycle_triggered(is_day_palette: bool) -> void:
	_is_day = is_day_palette
	_transition_palette()


## Smoothly transitions between day and night palettes
func _transition_palette() -> void:
	# Cancel any existing tween
	if _color_tween and _color_tween.is_valid():
		_color_tween.kill()

	# Create a new tween for smooth color transition
	_color_tween = create_tween()
	_color_tween.set_parallel(true)
	_color_tween.set_ease(Tween.EASE_IN_OUT)
	_color_tween.set_trans(Tween.TRANS_CUBIC)

	var target_bg_color: Color = DAY_COLOR if _is_day else NIGHT_COLOR
	var target_star_color: Color = DAY_STAR_COLOR if _is_day else NIGHT_STAR_COLOR

	# Tween the background modulate
	_color_tween.tween_property(self, "modulate", target_bg_color, transition_duration)

	# Tween each star layer's modulate
	for star_layer in _star_layers:
		_color_tween.tween_property(star_layer, "modulate", target_star_color, transition_duration)


## Applies palette immediately without transition (used for initialization)
func _apply_palette_immediate(is_day_palette: bool) -> void:
	_is_day = is_day_palette

	if _is_day:
		modulate = DAY_COLOR
		for star_layer in _star_layers:
			star_layer.modulate = DAY_STAR_COLOR
	else:
		modulate = NIGHT_COLOR
		for star_layer in _star_layers:
			star_layer.modulate = NIGHT_STAR_COLOR

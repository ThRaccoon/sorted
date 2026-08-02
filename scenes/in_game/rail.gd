class_name Rail
extends Area2D
@onready var anim: AnimatedSprite2D = $Anim
@onready var sfx: AudioStreamPlayer2D = $SFX
@onready var marker: Marker2D = $Marker2D
@onready var path: Path2D = $Path2D
@onready var package_pop_up: Sprite2D = $"../PackagePopUp"
@onready var tutorial_arrow_box: AnimatedSprite2D = $TutorialArrowBox
@onready var game_manager: Node = $"../GameManager"


var current_package = null
var is_first_package : bool = true
var can_open_package_info :bool = false
var is_mouse_inside :bool = false

var generator: PackageGenerator = PackageGenerator.new()
var travel_time: float = 2.0  # seconds to cross the whole belt

# tracks in-flight packages: { Package: float progress_ratio }
var _active_packages: Dictionary = {}

func _ready() -> void:
	sfx.stream = preload("res://assets/sfx/rail_loop_sfx.wav")

func _process(delta: float) -> void:
	if _active_packages.is_empty():
		return
	var curve_length := path.curve.get_baked_length()
	var to_remove: Array = []
	for package in _active_packages.keys():
		var progress: float = _active_packages[package]
		progress += delta / travel_time
		if progress >= 1.0:
			to_remove.append(package)
			continue
		_active_packages[package] = progress
		var local_pos: Vector2 = path.curve.sample_baked(progress * curve_length)
		package.global_position = path.to_global(local_pos)
	for package in to_remove:
		_active_packages.erase(package)

func start_rolling() -> void:
	anim.play("roll")
	await get_tree().create_timer(0.25).timeout
	sfx.play()
	_spawn_package()

func stop_rolling() -> void:
	anim.stop()
	sfx.stop()

func _spawn_package() -> void:
	var package: Package = generator.generate_package(1)
	get_tree().current_scene.add_child(package)
	package.global_position = path.to_global(path.curve.sample_baked(0.0))
	_active_packages[package] = 0.0

func _on_mouse_entered() -> void:
	is_mouse_inside = true

func _on_mouse_exited() -> void:
	is_mouse_inside = false

func _unhandled_input(event: InputEvent) -> void:
	if is_mouse_inside and can_open_package_info and event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			package_pop_up.visible = true
			tutorial_arrow_box.visible = false
			
func _on_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	stop_rolling()
	current_package = area
	game_manager.current_package_data = area.data
	package_pop_up._parse_data(
	current_package.data.number,
	current_package.data.address,
	current_package.data.weight,
	current_package.data.volume,
	current_package.data.is_flammable,
	current_package.data.is_fragile,
	current_package.data.is_radioactive,
	current_package.data.is_temperature_sensitive,
	current_package.data.keep_dry,
	current_package.data.requires_careful_handling,
	current_package.data.requires_upright
	)
	can_open_package_info = true
	print(current_package.data.active_criterias)
		
	if is_first_package:
		#await get_tree().create_timer(0.2).timeout
		tutorial_arrow_box.visible = true
		is_first_package = false
		
	
func _on_ship_pressed() -> void:
	current_package.queue_free()
	can_open_package_info = false
	package_pop_up.visible = false


func _on_hold_pressed() -> void:
	current_package.queue_free()
	can_open_package_info = false
	package_pop_up.visible = false

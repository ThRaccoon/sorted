class_name Rail
extends Area2D
@onready var anim: AnimatedSprite2D = $Anim
@onready var sfx: AudioStreamPlayer2D = $SFX
@onready var col: CollisionShape2D = $Col
@onready var marker: Marker2D = $Marker2D
@onready var path: Path2D = $Path2D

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
		_on_package_reached_end(package)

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

func _on_package_reached_end(package: Package) -> void:
	# hook for whatever happens next — enable inspection, hand off to next system, etc.
	package.enable_inspection()


func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	stop_rolling()
	

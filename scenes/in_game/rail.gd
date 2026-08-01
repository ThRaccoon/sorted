class_name Rail
extends Area2D

@onready var anim: AnimatedSprite2D = $Anim
@onready var sfx: AudioStreamPlayer2D = $SFX
@onready var col: CollisionShape2D = $Col

func _ready() -> void:
	sfx.stream = preload("res://assets/sfx/rail_loop_sfx.wav")

func start_rolling() -> void:
	anim.play("roll")
	await get_tree().create_timer(0.25).timeout
	sfx.play()
	
func stop_rolling() -> void:
	anim.stop()
	sfx.stop()

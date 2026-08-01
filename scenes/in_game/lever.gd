extends Area2D

@export var rail: Rail

@onready var anim: AnimatedSprite2D = $Anim
@onready var sfx: AudioStreamPlayer2D = $SFX

var is_mouse_inside := false
var can_use_lever :bool = true

func _ready() -> void:
	sfx.stream = preload("res://assets/sfx/lever_sfx.wav")
	anim.animation_finished.connect(_on_animation_finished)

func _on_mouse_entered() -> void:
	is_mouse_inside = true

func _on_mouse_exited() -> void:
	is_mouse_inside = false

func _unhandled_input(event: InputEvent) -> void:
	if is_mouse_inside and can_use_lever and event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			anim.play("click")
			sfx.play()
			rail.start_rolling()
			can_use_lever = false
			
func _on_animation_finished() -> void:
	anim.stop()
	anim.frame = 0

extends Sprite2D
@onready var node_text: Label = $NodeText
@onready var tutorial_arrow_node: AnimatedSprite2D = $"../NodeButton/TutorialArrowNode"
var is_first_time_closed :bool = true
@onready var game_manager: Node = $"../GameManager"
var node_button_is_active = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_close_button_pressed() -> void:
	visible = false
	if is_first_time_closed:
		game_manager._next_tutorial_step()
		is_first_time_closed = false
		


func _on_node_button_pressed() -> void:
	if node_button_is_active:
		visible = true
		tutorial_arrow_node.visible = false
	

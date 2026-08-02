extends Sprite2D
@onready var node_text: Label = $NodeText
@onready var tutorial_arrow_node: AnimatedSprite2D = $"../NodeButton/TutorialArrowNode"
var is_first_time_closed :bool = true
@onready var game_manager: Node = $"../GameManager"
var node_button_is_active = false

var criteria_statements: Array[String] = [
	"-Should be flammable",
	"-Should be fragile",
	"-Should be radioactive",
	"-Should be temperature sensitive",
	"-Should be kept dry",
	"-Should be handled carefully",
	"-Should be upright",
	# false versions, same order
	"-Should NOT be flammable",
	"-Should NOT be fragile",
	"-Should NOT be radioactive",
	"-Should NOT be temperature sensitive",
	"-Should NOT be kept dry",
	"-Should NOT be handled carefully",
	"-Should NOT be upright",
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _cache_nodes() -> void:
	if node_text == null:
		node_text = $NodeText

func _on_close_button_pressed() -> void:
	visible = false
	if is_first_time_closed:
		game_manager._next_tutorial_step()
		is_first_time_closed = false
		
func _on_node_button_pressed() -> void:
	if node_button_is_active:
		visible = true
		tutorial_arrow_node.visible = false
	
# Builds the display text from a criteria selection dictionary { index(0-6): bool }
func display_criteria(selection: Dictionary, quota: int) -> void:
	_cache_nodes()
	var lines: Array[String] = []
	var keys: Array = selection.keys()
	keys.sort() # keep a consistent order (0-6)

	for key in keys:
		var value: bool = selection[key]
		var statement_index: int = key if value else key + 7
		lines.append(criteria_statements[statement_index])
	
	var header: String = "Today's quota is at least %d packages.\nShip only packages that are:" % quota
	node_text.text = header + "\n" + "\n".join(lines)

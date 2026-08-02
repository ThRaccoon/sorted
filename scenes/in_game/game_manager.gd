extends Node

@onready var clock_label: Label = $"../Clock/ClockLabel"
#tutorial
@onready var tutorial_arrow_node: AnimatedSprite2D = $"../NodeButton/TutorialArrowNode"
var tutorial_step :int = 0
@onready var tutorial_arrow_lever: AnimatedSprite2D = $"../Lever/TutorialArrowLever"
#===
#manager
@onready var manager_speach: Label = $"../Manager/Speach"
@onready var manager_sfx: AudioStreamPlayer2D = $"../Manager/SFX"
@onready var manager: AnimatedSprite2D = $"../Manager"
var manager_ok_button_first_time_pressed :bool = true
#===

#lever
@onready var lever: Area2D = $"../Lever"
#====
#node
@onready var node_pop_up: Sprite2D = $"../NodePopUp"
#===
#await sfx
var _sfx_timer_id := 0
#=====
#calendar
@onready var calendar_label: Label = $"../Calendar/CalendarLabel"
#=====

#levels
var day_number :int = 1
var fail_count :int = 0
var max_number_fails :int = 5
var shift_length :float = 300 #in second 
var is_shift_started :bool = false
var time_accumulator :float = 0.0
#=====


var mistake_replicas = {
	0: "Hey, that's not correct.\nBe more careful.",
	1: "That's a mistake.\nPay closer attention.",
	2: "This is not acceptable.\nYou need to do better!",
	3: "How many times do I have to tell you?\nThis is serious!",
	4: "THIS IS UNACCEPTABLE!\nYou're putting the whole operation at risk!",
	5: "YOU'RE FIRED!\nPack your thinks and leave now!"
}

var tutorial_replicas = {
	0: "Welcome to your new job!\nYour task is to inspect packages and\ndecide whether to Ship or Hold them.",
	1: "Check today's quota and\nshipping criteria on the\nclipboard at your workstation.",
	2: "Pull the red lever to bring in\nthe next package.",
	3:"Every package has an information label.\nUse the details on the label to decide\nif it meets today's criteria."
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_update_clock() 
	_next_tutorial_step()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_shift_timer(delta)
	_update_calendar() 

func _shift_timer(delta) -> void:
	if is_shift_started:
		time_accumulator += delta
		if time_accumulator >= 0.5:
			time_accumulator -= 0.5
			shift_length -= 0.5
			_update_clock()
			if shift_length <= 0:
				shift_length = 0
				is_shift_started = false
				# do whatever should happen when it reaches 0
				_on_shift_ended()
				
# 1 2 3 . 4
func _update_clock() -> void:
	var whole: int = int(shift_length)              
	var first_digit: int = whole / 100 % 10          
	var second_digit: int = whole / 10 % 10         
	var third_digit: int = whole % 10               
	var fourth_digit: int = int(round(shift_length * 10)) % 10
	var result :String = " " + str(first_digit)+" "+str(second_digit)+"  "+str(third_digit)+" "+ str(fourth_digit)
	clock_label.text = result
	
	
	
func _on_shift_ended() -> void:
	pass
	
func _next_tutorial_step() -> void:
	manager.visible = true
	play_manager_sfx()
	manager_speach.text = tutorial_replicas[tutorial_step]
	tutorial_step+=1
	print(tutorial_step)
	if tutorial_step == 2:
		node_pop_up.node_button_is_active = true
	if tutorial_step == 3:
		tutorial_arrow_lever.visible = true
		lever.can_use_lever = true
	
		
func play_manager_sfx():
	manager_sfx.play()
		
	if tutorial_step >= 1:
		_sfx_timer_id += 1
		var this_call_id = _sfx_timer_id
		await get_tree().create_timer(15.0).timeout
		if this_call_id == _sfx_timer_id:
			manager.visible = false
			manager_sfx.stop()

func _on_manager_ok_button_pressed() -> void:
	manager_sfx.stop()
	manager.visible = false
	if manager_ok_button_first_time_pressed:
		_next_tutorial_step()
		tutorial_arrow_node.visible = true
		manager_ok_button_first_time_pressed = false


func _on_ship_pressed() -> void:
	pass # Replace with function body.


func _on_hold_pressed() -> void:
	pass # Replace with function body.

func _update_calendar() -> void:
	if day_number == 1:
		calendar_label.text = "MON"
	if day_number == 2:
		calendar_label.text = "TUE"
	if day_number == 3:
		calendar_label.text = "WED"
	if day_number == 4:
		calendar_label.text = "THI"
	if day_number == 5:
		calendar_label.text = "FRI"

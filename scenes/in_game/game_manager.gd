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
@onready var manager_ok_button: TextureButton = $"../Manager/ManagerOkButton"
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
var quota: int = 1 # change to 5 
var day_number :int = 1
var max_number_fails :int = 5
var shift_length :float = 600 #in second 
var is_shift_started :bool = false
var time_accumulator :float = 0.0
var correct_choices: int = 0
var mistake_choices: int = 0
#=====

#package evaluation
var current_package_data: PackageData = null
var current_criteria_selection: Dictionary = {}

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
	current_criteria_selection = generate_criteria_selection(day_number)
	node_pop_up.display_criteria(current_criteria_selection, quota)
	print(current_criteria_selection)
	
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
				


func _update_clock() -> void:
	var whole: int = int(shift_length)              
	var first_digit: int = whole / 100 % 10          
	var second_digit: int = whole / 10 % 10         
	var third_digit: int = whole % 10               
	var fourth_digit: int = int(round(shift_length * 10)) % 10
	var result :String = " " + str(first_digit)+" "+str(second_digit)+"   "+str(third_digit)+" "+ str(fourth_digit)
	clock_label.text = result
	
	
	
func _on_shift_ended() -> void:
	manager.visible = true
	play_manager_sfx()
	manager_speach.text = "YOU'RE FIRED!\nToo slow.\nPack up and leave!"
	lever.can_use_lever = false
	manager_ok_button.visible = false
	tutorial_arrow_lever.visible = false
	is_shift_started = false
	await get_tree().create_timer(7.0).timeout
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
	
	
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
	
func _next_mistake_made() -> void:
	manager.visible = true
	play_manager_sfx()
	manager_speach.text = mistake_replicas[mistake_choices]
	if mistake_choices == max_number_fails:
		is_shift_started = false
		lever.can_use_lever = false
		manager_ok_button.visible = false
		tutorial_arrow_lever.visible = false
		await get_tree().create_timer(7.0).timeout
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
		
func play_manager_sfx():
	manager_sfx.play()
	manager_ok_button.visible = true
		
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

func _on_ship_pressed() -> void:
	var result: bool = compare_criteria(current_criteria_selection, current_package_data)
	tutorial_arrow_lever.visible = true
	lever.can_use_lever = true
	if result:
		correct_choices += 1
		if(correct_choices >= quota):
			_next_day()
	else:
		_next_mistake_made()
		mistake_choices += 1
		
	
	
func _on_hold_pressed() -> void:
	var result: bool = compare_criteria(current_criteria_selection, current_package_data)
	tutorial_arrow_lever.visible = true
	lever.can_use_lever = true
	if !result:
		correct_choices += 1
		if(correct_choices >= quota):
			_next_day()
	else:
		_next_mistake_made()
		mistake_choices += 1
		
	
	
# Randomly picks N unique criteria (out of the 7 flag-type ones, indices 0-6)
# and randomly decides if each should be true or false.
# Returns a Dictionary { criteria_index: bool }
func generate_criteria_selection(n: int) -> Dictionary:
	
	var indices: Array = range(7) # 0..6
	indices.shuffle()
	n = clampi(n, 0, 7)

	var selection: Dictionary = {}
	for i in range(n):
		var idx: int = indices[i]
		selection[idx] = randi() % 2 == 0 # true or false
	return selection

# Compares a criteria selection dictionary (indices 0-6) against actual PackageData
# by offsetting each key by 4 to match PackageData's property order.
# Returns true if the package matches ALL conditions in the selection.
func compare_criteria(selection: Dictionary, package_data: PackageData) -> bool:
	# order must match PackageData's bool exports, offset by 4
	var criteria_getters: Array[Callable] = [
		func(): return package_data.is_flammable,
		func(): return package_data.is_fragile,
		func(): return package_data.is_radioactive,
		func(): return package_data.is_temperature_sensitive,
		func(): return package_data.keep_dry,
		func(): return package_data.requires_careful_handling,
		func(): return package_data.requires_upright,
	]

	for key in selection.keys():
		var expected: bool = selection[key]
		var actual: bool = criteria_getters[key].call()
		if actual != expected:
			return false
	return true
	
func _next_day() -> void:
	if day_number < 5 :
		manager.visible = true
		play_manager_sfx()
		manager_speach.text ="Shift complete! Great job!\nThe next shift starts soon."
		lever.can_use_lever = false
		tutorial_arrow_lever.visible = false
		manager_ok_button.visible = false
		is_shift_started = false
		await get_tree().create_timer(7.0).timeout
		lever.can_use_lever = true
		quota +=2
		day_number += 1
		max_number_fails = 5
		shift_length = 600
		time_accumulator = 0.0
		correct_choices = 0
		mistake_choices = 0
		_update_calendar()
		_update_clock()
		current_criteria_selection = generate_criteria_selection(day_number)
		node_pop_up.display_criteria(current_criteria_selection, quota)
		manager.visible = false
		tutorial_arrow_node.visible = true
		tutorial_arrow_lever.visible = true
	else:
		manager.visible = true
		play_manager_sfx()
		manager_speach.text = "You've shipped it!\nThanks for playing Ship It!\nWe hope you had fun!"
		lever.can_use_lever = false
		tutorial_arrow_lever.visible = false
		manager_ok_button.visible = false
		await get_tree().create_timer(7.0).timeout
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
		
	 

extends Node

var day_number :int = 1
var fail_count :int = 0
var max_number_fails :int = 5
var shift_length :float = 180 #in second 
var is_shift_started :bool = true
var time_accumulator: float = 0.0
@onready var clock_label: Label = $"../Clock/ClockLabel"

var mistake_replicas = {
	0: "Hey, that's not correct.\nBe more careful.",
	1: "That's a mistake.\nPay closer attention.",
	2: "This is not acceptable.\nYou need to do better!",
	3: "How many times do I have to tell you?\nThis is serious!",
	4: "THIS IS UNACCEPTABLE!\nYou're putting the whole operation at risk!",
	5: "YOU'RE FIRED!\nPack your thinks and leave now!"
}

var tutorial_replicas = {
	0: "Welcome to our warehouse.",
	1: ""
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_shift_timer(delta)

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
	var result :String = " " + str(first_digit)+" "+str(second_digit)+"    "+str(third_digit)+" "+ str(fourth_digit)
	clock_label.text = result
	
	
	
func _on_shift_ended() -> void:
	pass

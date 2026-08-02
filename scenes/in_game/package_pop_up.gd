extends Sprite2D
@onready var number: Label = $Number
@onready var address: Label = $Address
@onready var weight: Label = $Weight
@onready var volume: Label = $Volume
@onready var flammable_tick: Sprite2D = $Flammable/FlammableTick
@onready var fragile_tick: Sprite2D = $Fragile/FragileTick
@onready var radioactive_tick: Sprite2D = $Radioactive/RadioactiveTick
@onready var temperature_tick: Sprite2D = $TemperatureSensitive/TemperatureTick
@onready var keep_dry_tick: Sprite2D = $KeepDry/KeepDryTick
@onready var careful_handling_tick: Sprite2D = $CarefulHandling/CarefulHandlingTick
@onready var up_right_tick: Sprite2D = $UpRight/UpRightTick


const DIRECTION_NAMES := {
	Enums.Address.N: "North St . ",
	Enums.Address.NE: "North East St . ",
	Enums.Address.E: "East St . ",
	Enums.Address.SE: "South East St . ",
	Enums.Address.S: "South St . ",
	Enums.Address.SW: "South West St . ",
	Enums.Address.W: "West St . ",
	Enums.Address.NW: "North West St . ",
}

func _parse_data(_number:int, _address:Enums.Address, _weight:int, 
	_volume:int, _is_flammable:bool, _is_fragile:bool,
	_is_radioactive: bool, _is_temperature_sensitive: bool,
	_keep_dry: bool, _requires_careful_handling: bool, _requires_upright: bool):
		number.text = "  Number: " + str(_number)
		address.text = "  Address: " + DIRECTION_NAMES[_address] + str(randi_range(1,99))
		weight.text = "  Weight: " + str(_weight)
		volume.text = "  Volume: " + str(_volume)
		flammable_tick.visible = _is_flammable
		fragile_tick.visible = _is_fragile
		radioactive_tick.visible = _is_radioactive
		temperature_tick.visible = _is_temperature_sensitive
		keep_dry_tick.visible = _keep_dry
		careful_handling_tick.visible = _requires_careful_handling
		up_right_tick.visible = _requires_upright


func _on_close_button_pressed() -> void:
		visible = false

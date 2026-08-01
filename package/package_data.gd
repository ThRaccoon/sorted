class_name PackageData
extends Resource

@export var number: int
@export var address: Enums.Address

@export var weight: int
@export var volume: int

@export var is_flammable: bool
@export var is_fragile: bool
@export var is_radioactive: bool
@export var is_temperature_sensitive: bool
@export var keep_dry: bool
@export var requires_careful_handling: bool
@export var requires_upright: bool

var active_criterias: Array[Enums.CriteriaType] = []

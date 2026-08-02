class_name PackageGenerator

var package_scene: PackedScene = preload("uid://dmnufiocoah1x")

var presets: Array[PackagePreset] = [
	preload("uid://8rjqp1hey4i3"),
	preload("uid://561xiiafh41r"),
	preload("uid://dyybhl15bxypi"),
	preload("uid://bhmqh2y8wbse8"),
]

var stickers: Dictionary = {
	Enums.CriteriaType.IS_FLAMMABLE: preload("uid://0g4giixv22ud"),
	Enums.CriteriaType.IS_FRAGILE: preload("uid://cfoqmt8ych418"),
	Enums.CriteriaType.IS_RADIOACTIVE: preload("uid://61c55hlfpw6i"),
	Enums.CriteriaType.IS_TEMPERATURE_SENSITIVE: preload("uid://dc5tu4tuwl2eb"),
	Enums.CriteriaType.KEEP_DRY: preload("uid://3m6hdjjy4ny7"),
	Enums.CriteriaType.REQUIRES_CAREFUL_HANDLING: preload("uid://ns1vlsxc7n07"),
	Enums.CriteriaType.REQUIRES_UPRIGHT: preload("uid://ooki57bchs2x"),
}

func generate_package(day_required_count: int) -> Package:
	var data := PackageData.new()
	data.number = randi_range(1000000000, 9999999999)
	data.address = Enums.Address.values().pick_random()
	data.weight = randi_range(1, 20)
	data.volume = randi_range(1, 4)

	var all_criteria: Array = Enums.CriteriaType.values()
	# first 4 enum values are always active (NUMBER, ADDRESS, VOLUME, WEIGHT)
	var base_criteria: Array = all_criteria.slice(0, 4)
	var flag_criteria: Array = all_criteria.slice(4)
	flag_criteria.shuffle()

	var true_count: int = min(day_required_count + randi_range(1, 2), flag_criteria.size())

	var active: Array[Enums.CriteriaType] = []
	active.assign(base_criteria)
	active.append_array(flag_criteria.slice(0, true_count))
	data.active_criterias = active

	for c in active:
		match c:
			# ADDRESS / NUMBER / VOLUME / WEIGHT need no assignment, values are already random above
			Enums.CriteriaType.IS_FLAMMABLE: data.is_flammable = true
			Enums.CriteriaType.IS_FRAGILE: data.is_fragile = true
			Enums.CriteriaType.IS_RADIOACTIVE: data.is_radioactive = true
			Enums.CriteriaType.IS_TEMPERATURE_SENSITIVE: data.is_temperature_sensitive = true
			Enums.CriteriaType.KEEP_DRY: data.keep_dry = true
			Enums.CriteriaType.REQUIRES_CAREFUL_HANDLING: data.requires_careful_handling = true
			Enums.CriteriaType.REQUIRES_UPRIGHT: data.requires_upright = true

	# build the actual package node
	var package: Package = package_scene.instantiate()
	package.data = data
	package.apply_preset(presets.pick_random())

	# only flag-type active criteria are eligible for a sticker
	var stickerable: Array = active.filter(func(c): return stickers.has(c))
	if stickerable.size() > 0:
		var shown: Enums.CriteriaType = stickerable.pick_random()
		package.apply_sticker(stickers[shown])
	else:
		package.apply_sticker(null)
	return package

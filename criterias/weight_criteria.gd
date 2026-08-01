class_name WeightCriteria
extends BaseCriteria

@export var max_weight: float

func check(data: PackageData) -> bool:
	return data.weight <= max_weight

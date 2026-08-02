class_name WeightCriteria
extends BaseCriteria

var max_weight: float

func check(data: PackageData) -> bool:
	return data.weight <= max_weight

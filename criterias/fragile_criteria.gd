class_name FragileCriteria
extends BaseCriteria

@export var expected: bool = true

func check(data: PackageData) -> bool:
	return data.is_fragile == expected

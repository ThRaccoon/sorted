class_name SizeCriteria
extends BaseCriteria

@export var min_size: Vector2
@export var max_size: Vector2

func check(data: PackageData) -> bool:
	return data.size.x >= min_size.x and data.size.x <= max_size.x \
		and data.size.y >= min_size.y and data.size.y <= max_size.y

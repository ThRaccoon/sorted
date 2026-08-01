class_name BaseCriteria 
extends Resource

@export var description: String

# Override in subclasses
func check(data: PackageData) -> bool:
	return true

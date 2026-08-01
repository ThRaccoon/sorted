class_name Package
extends Area2D

@export var data: PackageData
@export var preset: PackagePreset

var box_spr: Sprite2D
var sticker_spr: Sprite2D

func _ready() -> void:
	_cache_nodes()
	input_pickable = false
	monitorable = true

func _cache_nodes() -> void:
	if box_spr == null:
		box_spr = $BoxSpr
	if sticker_spr == null:
		sticker_spr = $StickerSpr

func apply_preset(p: PackagePreset) -> void:
	_cache_nodes()
	preset = p
	box_spr.texture = p.texture
	sticker_spr.position = p.sticker_pos

func apply_sticker(texture: Texture2D) -> void:
	_cache_nodes()
	sticker_spr.texture = texture
	sticker_spr.visible = texture != null

func enable_inspection() -> void:
	input_pickable = true

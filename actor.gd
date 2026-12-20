class_name Actor
extends Node2D

const TILE_SIZE := 16

var cell := Vector2i.ZERO:
	set(value):
		cell = value
		position = Vector2(cell * TILE_SIZE)

func _ready() -> void:
	cell = Vector2i(position / TILE_SIZE)

func _process(_delta: float) -> void:
	pass

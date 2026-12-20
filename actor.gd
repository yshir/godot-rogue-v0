class_name Actor
extends Node2D

const TILE_SIZE := 16

@export var display_name := "Hero"
@export var max_hp := 20
@export var attack := 3

var hp := 0

var cell := Vector2i.ZERO:
	set(value):
		cell = value
		position = Vector2(cell * TILE_SIZE)

func _ready() -> void:
	hp = max_hp
	cell = Vector2i(position / TILE_SIZE)

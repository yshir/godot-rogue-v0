class_name Actor
extends Node2D

const TILE_SIZE := 16
const STEP_TIME := 0.08

@export var display_name := "Hero"
@export var max_hp := 20
@export var attack := 3

var hp := 0

var cell := Vector2i.ZERO:
	set(value):
		cell = value
		position = Vector2(cell * TILE_SIZE)

var tween: Tween

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	hp = max_hp
	cell = Vector2i(position / TILE_SIZE)

func step_to(new_cell: Vector2i) -> void:
	var from := sprite.global_position
	cell = new_cell
	sprite.global_position = from
	restart_tween().tween_property(sprite, "position", Vector2.ZERO, STEP_TIME)

func bump(direction: Vector2i) -> void:
	var t := restart_tween()
	t.tween_property(sprite, "position", Vector2(direction * 4), STEP_TIME / 2)
	t.tween_property(sprite, "position", Vector2.ZERO, STEP_TIME / 2)

func restart_tween() -> Tween:
	if tween:
		tween.kill()
	tween = create_tween()
	return tween

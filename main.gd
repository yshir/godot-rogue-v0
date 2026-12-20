extends Node

const DIRECTIONS := {
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
}

@onready var player: Actor = $Player

func _unhandled_input(event: InputEvent) -> void:
	for action: String in DIRECTIONS:
		if event.is_action_pressed(action, true):
			player_turn(DIRECTIONS[action])
			return
	if event.is_action_pressed("wait", true):
		end_turn()

func player_turn(direction: Vector2i) -> void:
	if try_move(player, direction):
		end_turn()

func try_move(actor: Actor, direction: Vector2i) -> bool:
	var target := actor.cell + direction
	if not $Dungeon.is_walkable(target) or actor_at(target) != null:
		return false
	actor.cell = target
	return true

func actor_at(cell: Vector2i) -> Actor:
	if player.cell == cell:
		return player
	for enemy: Actor in $Enemies.get_children():
		if enemy.cell == cell:
			return enemy
	return null

func end_turn() -> void:
	enemies_turn()

func enemies_turn() -> void:
	for enemy: Actor in $Enemies.get_children():
		try_move(enemy, chase_direction(enemy.cell, player.cell))

# This is naive algorithm.
# TODO: path-finding
func chase_direction(from: Vector2i, to: Vector2i) -> Vector2i:
	var diff := to - from
	if absi(diff.x) >= absi(diff.y):
		return Vector2i(signi(diff.x), 0)
	return Vector2i(0, signi(diff.y))

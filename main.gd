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
			try_move(player, DIRECTIONS[action])

func try_move(actor: Actor, direction: Vector2i):
	var target := actor.cell + direction
	if $Dungeon.is_walkable(target):
		actor.cell = target

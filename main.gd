extends Node

const DIRECTIONS := {
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
}

const MAX_ENEMIES_PER_ROOM := 2

const POTION := Vector2i(0, 2)
const POTION_CHANCE := 0.3
const POTION_HEAL := 8

@export var slime_scene: PackedScene
@export var skeleton_scene: PackedScene

@onready var player: Actor = $Player

var is_game_over := false
var depth := 0

func _ready() -> void:
	new_floor()

func _unhandled_input(event: InputEvent) -> void:
	if is_game_over:
		if event.is_action_pressed("restart"):
			get_tree().reload_current_scene()
		return
	for action: String in DIRECTIONS:
		if event.is_action_pressed(action, true):
			player_turn(DIRECTIONS[action])
			return
	if event.is_action_pressed("wait", true):
		end_turn()

func new_floor() -> void:
	depth += 1
	for enemy: Actor in $Enemies.get_children():
		remove_enemy(enemy)
	$Items.clear()
	$Dungeon.generate()
	var rooms: Array[Rect2i] = $Dungeon.rooms
	player.cell = rooms[0].get_center()
	for room in rooms.slice(1):
		spawn_enemies(room)
		if randf() < POTION_CHANCE:
			$Items.set_cell(random_cell_in(room), 0, POTION)
	$Fog.cover($Dungeon.get_used_rect())
	log_message("Welcome to B%dF" % depth)
	refresh()
	
func spawn_enemies(room: Rect2i) -> void:
	for _i in randi_range(0, MAX_ENEMIES_PER_ROOM):
		var cell := random_cell_in(room)
		if actor_at(cell):
			continue
		var scene := slime_scene
		if randf() < skeleton_chance():
			scene = skeleton_scene
		var enemy: Actor = scene.instantiate()
		enemy.cell = cell
		$Enemies.add_child(enemy)

func skeleton_chance() -> float:
	return clampf((depth - 2) * 0.15, 0.0, 0.6)

func random_cell_in(room: Rect2i) -> Vector2i:
	return Vector2i(
		randi_range(room.position.x, room.end.x - 1),
		randi_range(room.position.y, room.end.y - 1),
	)

func player_turn(direction: Vector2i) -> void:
	var enemy := actor_at(player.cell + direction)
	if enemy:
		attack(player, enemy)
		end_turn()
	elif try_move(player, direction):
		if $Dungeon.is_stairs(player.cell):
			new_floor()
		else:
			pick_up_item(player.cell)
			end_turn()

func try_move(actor: Actor, direction: Vector2i) -> bool:
	var target := actor.cell + direction
	if not $Dungeon.is_walkable(target) or actor_at(target) != null:
		return false
	actor.step_to(target)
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
	refresh()
	
func refresh() -> void:
	var view: Array[Vector2i] = $Dungeon.get_visible_cells(player.cell)
	$Fog.reveal(view)
	for enemy: Actor in $Enemies.get_children():
		enemy.visible = view.has(enemy.cell)
	$HUD.update_status(player.hp, player.max_hp, depth)

func enemies_turn() -> void:
	var view: Array[Vector2i] = $Dungeon.get_visible_cells(player.cell)
	for enemy: Actor in $Enemies.get_children():
		if is_game_over:
			return
		if is_adjacent(enemy.cell, player.cell):
			attack(enemy, player)
		elif view.has(enemy.cell):
			var path: Array[Vector2i] = $Dungeon.find_path(enemy.cell, player.cell)
			if path.size() >= 2:
				try_move(enemy, path[1] - enemy.cell)
		else:
			try_move(enemy, DIRECTIONS.values().pick_random())

func is_adjacent(a: Vector2i, b: Vector2i) -> bool:
	var diff := a - b
	return absi(diff.x) + absi(diff.y) == 1

func attack(attacker: Actor, defender: Actor) -> void:
	attacker.bump(defender.cell - attacker.cell)
	defender.hp = maxi(defender.hp - attacker.attack, 0)
	log_message("%s attacks %s. (%d damage)" % [attacker.display_name, defender.display_name, attacker.attack])
	if defender.hp > 0:
		return
	log_message("%s is defeated." % defender.display_name)
	if defender == player:
		game_over()
	else:
		remove_enemy(defender)

func pick_up_item(cell: Vector2i) -> void:
	if $Items.get_cell_atlas_coords(cell) != POTION:
		return
	$Items.erase_cell(cell)
	player.hp = mini(player.hp + POTION_HEAL, player.max_hp)
	log_message("%s drinks a potion. (+%d HP)" % [player.display_name, POTION_HEAL])
		
func game_over() -> void:
	is_game_over = true
	player.hide()
	log_message("You reached B%dF. Press R to restart." % depth)
	
func remove_enemy(enemy: Actor) -> void:
	$Enemies.remove_child(enemy)
	enemy.queue_free()
	
func log_message(text: String) -> void:
	$HUD.add_message(text)

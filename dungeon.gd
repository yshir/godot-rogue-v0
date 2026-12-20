extends TileMapLayer

const MAP_SIZE := Vector2i(40, 20)
const ROOM_ATTEMPTS := 30
const ROOM_MIN_SIZE := Vector2i(4, 3)
const ROOM_MAX_SIZE := Vector2i(9, 6)

const SOURCE_ID := 0
const FLOOR := Vector2i(0, 0)
const WALL := Vector2i(1, 0)
const STAIRS := Vector2i(2, 0)

var rooms: Array[Rect2i] = []
var astar := AStarGrid2D.new()

func is_walkable(cell: Vector2i) -> bool:
	var data := get_cell_tile_data(cell)
	return data != null and data.get_custom_data("walkable")

func generate() -> void:
	clear()
	rooms.clear()
	
	for y in MAP_SIZE.y:
		for x in MAP_SIZE.x:
			set_cell(Vector2i(x, y), SOURCE_ID, WALL)
	
	for _i in ROOM_ATTEMPTS:
		var size := Vector2i(
			randi_range(ROOM_MIN_SIZE.x, ROOM_MAX_SIZE.x),
			randi_range(ROOM_MIN_SIZE.y, ROOM_MAX_SIZE.y),
		)
		var pos := Vector2i(
			randi_range(1, MAP_SIZE.x - size.x - 1),
			randi_range(1, MAP_SIZE.y - size.y - 1),
		)
		var room := Rect2i(pos, size)
		if overlaps_any(room):
			continue
		carve_room(room)
		if not rooms.is_empty():
			carve_corridor(rooms[-1].get_center(), room.get_center())
		rooms.append(room)
		
	if rooms.size() < 2:
		generate()
		return
	
	set_cell(rooms[-1].get_center(), SOURCE_ID, STAIRS)
	update_astar()
	
func update_astar() -> void:
	astar.region = Rect2i(Vector2i.ZERO, MAP_SIZE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for cell in get_used_cells():
		astar.set_point_solid(cell, not is_walkable(cell))

func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	return astar.get_id_path(from, to)

func overlaps_any(room: Rect2i) -> bool:
	for other in rooms:
		if other.intersects(room.grow(1)):
			return true
	return false

func carve_room(room: Rect2i) -> void:
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			set_cell(Vector2i(x, y), SOURCE_ID, FLOOR)

func carve_corridor(from: Vector2i, to: Vector2i) -> void:
	var corner := Vector2i(to.x, from.y)
	if randi() % 2 == 0:
		corner = Vector2i(from.x, to.y)
	carve_line(from, corner)
	carve_line(corner, to)

func carve_line(from: Vector2i, to: Vector2i) -> void:
	var cell := from
	set_cell(cell, SOURCE_ID, FLOOR)
	while cell != to:
		cell += (to - cell).sign()
		set_cell(cell, SOURCE_ID, FLOOR)

func is_stairs(cell: Vector2i) -> bool:
	return get_cell_atlas_coords(cell) == STAIRS

func get_visible_cells(from: Vector2i) -> Array[Vector2i]:
	var area := Rect2i(from - Vector2i.ONE, Vector2i(3, 3))
	for room in rooms:
		if room.has_point(from):
			area = room.grow(1)
			break
	var cells: Array[Vector2i] = []
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			cells.append(Vector2i(x, y))
	return cells

extends TileMapLayer

const SOURCE_ID := 0
const UNSEEN := Vector2i(3, 0)
const SEEN := Vector2i(4, 0)

var visible_cells: Array[Vector2i] = []

func cover(area: Rect2i) -> void:
	visible_cells.clear()
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			set_cell(Vector2i(x, y), SOURCE_ID, UNSEEN)

func reveal(cells: Array[Vector2i]) -> void:
	for cell in visible_cells:
		set_cell(cell, SOURCE_ID, SEEN)
	visible_cells = cells
	for cell in visible_cells:
		erase_cell(cell)

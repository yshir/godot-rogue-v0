extends TileMapLayer


func is_walkable(cell: Vector2i) -> bool:
	var data := get_cell_tile_data(cell)
	return data != null and data.get_custom_data("walkable")

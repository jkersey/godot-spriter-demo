class_name NPC
extends "res://scripts/character.gd"

var _player: Character


func setup(tilemap: TileMap, start_tile: Vector2i, player: Character = null) -> void:
	_player = player
	super.setup(tilemap, start_tile)
	_start_random_walk()


func _step() -> void:
	if _punching:
		return
	if _player and not _path.is_empty():
		var next_tile := _path[0]
		if next_tile == _player.current_tile:
			_path.clear()
			_facing = _direction_from_delta(next_tile - _current_tile)
			punch()
			return
	super._step()


func _start_random_walk() -> void:
	while is_inside_tree():
		await _wait_for_idle()
		if not is_inside_tree():
			return
		await get_tree().create_timer(randf_range(1.0, 3.0)).timeout
		if not is_inside_tree():
			return
		walk_to(_random_tile())


func _wait_for_idle() -> void:
	while (_walking or _punching) and is_inside_tree():
		await get_tree().process_frame


func _random_tile() -> Vector2i:
	return Vector2i(randi_range(0, GRID_SIZE.x - 1), randi_range(0, GRID_SIZE.y - 1))

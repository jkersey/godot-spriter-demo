class_name Character
extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _tilemap: TileMap
var _current_tile: Vector2i
var _path: Array[Vector2i] = []
var _facing: String = "southeast"
var _walking: bool = false
var _punching: bool = false

var current_tile: Vector2i:
	get: return _current_tile

const WALK_DURATION := 0.6
const GRID_SIZE := Vector2i(20, 20)


func setup(tilemap: TileMap, start_tile: Vector2i) -> void:
	_tilemap = tilemap
	_current_tile = start_tile
	global_position = _tilemap.to_global(_tilemap.map_to_local(start_tile))
	_play_idle()


func punch() -> void:
	if _punching:
		return
	_punching = true
	_walking = false
	_path.clear()
	var anim_name := "punch_" + _facing
	sprite.sprite_frames.set_animation_loop(anim_name, false)
	sprite.play(anim_name)
	await sprite.animation_finished
	_punching = false
	_play_idle()


func walk_to(target_tile: Vector2i) -> void:
	if _punching or target_tile == _current_tile:
		return

	var astar := AStarGrid2D.new()
	astar.region = Rect2i(Vector2i.ZERO, GRID_SIZE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.update()

	if not astar.is_in_boundsv(target_tile):
		return

	var raw := astar.get_id_path(_current_tile, target_tile)
	_path.clear()
	for p in raw:
		_path.append(Vector2i(p))

	if _path.size() > 1:
		_path.remove_at(0)

	if not _walking:
		_step()


func _step() -> void:
	if _path.is_empty():
		_walking = false
		_play_idle()
		return

	_walking = true
	var next_tile := _path[0]
	_path.remove_at(0)

	_facing = _direction_from_delta(next_tile - _current_tile)
	_current_tile = next_tile

	sprite.play("walk_" + _facing)

	var tween := create_tween()
	tween.tween_property(self, "global_position", _tilemap.to_global(_tilemap.map_to_local(next_tile)), WALK_DURATION)
	tween.tween_callback(_step)


func _process(_delta: float) -> void:
	z_index = int(global_position.y)


func _play_idle() -> void:
	sprite.play("idle_" + _facing)


func _direction_from_delta(d: Vector2i) -> String:
	match d:
		Vector2i(1, 0):   return "southeast"
		Vector2i(-1, 0):  return "northwest"
		Vector2i(0, 1):   return "southwest"
		Vector2i(0, -1):  return "northeast"
		Vector2i(1, 1):   return "south"
		Vector2i(-1, -1): return "north"
		Vector2i(1, -1):  return "east"
		Vector2i(-1, 1):  return "west"
		_: return _facing

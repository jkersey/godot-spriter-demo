extends Node2D

@onready var tilemap: TileMap = $TileMap
@onready var player: Character = $Player
@onready var npc: NPC = $NPC


func _ready() -> void:
	tilemap.tile_set = _create_floor_tileset()
	_paint_floor(20, 20)
	var viewport_center := get_viewport_rect().size / 2
	var map_center := tilemap.map_to_local(Vector2i(10, 10))
	tilemap.position = viewport_center - map_center
	player.setup(tilemap, Vector2i(10, 10))
	var npc_start := _random_start_tile()
	npc.setup(tilemap, npc_start, player)


func _random_start_tile() -> Vector2i:
	var player_tile := Vector2i(10, 10)
	var tile := Vector2i(randi_range(0, 19), randi_range(0, 19))
	while tile == player_tile:
		tile = Vector2i(randi_range(0, 19), randi_range(0, 19))
	return tile


func _create_floor_tileset() -> TileSet:
	# Draw a diamond tile with a subtle grid edge
	var img := Image.create(64, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var fill  := Color(0.35, 0.50, 0.35)
	var edge  := Color(0.25, 0.38, 0.25)
	for y in range(32):
		for x in range(64):
			if absf(x - 32.0) / 64.0 + absf(y - 16.0) / 32.0 <= 0.5:
				var on_edge := absf(x - 32.0) / 64.0 + absf(y - 16.0) / 32.0 > 0.44
				img.set_pixel(x, y, edge if on_edge else fill)

	var tex := ImageTexture.create_from_image(img)

	var source := TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = Vector2i(64, 32)
	source.create_tile(Vector2i(0, 0))

	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tileset.tile_size = Vector2i(64, 32)
	tileset.add_source(source)
	return tileset


func _paint_floor(cols: int, rows: int) -> void:
	for x in range(cols):
		for y in range(rows):
			tilemap.set_cell(0, Vector2i(x, y), 0, Vector2i(0, 0))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
			and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		if event.ctrl_pressed:
			player.punch()
		else:
			var local_pos := tilemap.to_local(get_global_mouse_position())
			var clicked_tile := tilemap.local_to_map(local_pos)
			player.walk_to(clicked_tile)

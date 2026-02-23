extends Node2D

const TILE_SIZE = 64
const CHUNK_WIDTH = 12
const CHUNK_HEIGHT = 20
const MAX_DEPTH_TILES = 1000 # Max generation depth

var block_health = {}
# block properties: { health_max: int, drop: String, color: Color }
const TILE_TYPES = {
	1: {"name": "dirt", "hp": 3, "drop": "", "color": Color(0.4, 0.2, 0.1)},
	2: {"name": "coal", "hp": 5, "drop": "coal", "color": Color(0.1, 0.1, 0.1)},
	3: {"name": "copper", "hp": 7, "drop": "copper", "color": Color(0.8, 0.4, 0.2)},
	4: {"name": "iron", "hp": 10, "drop": "iron", "color": Color(0.8, 0.8, 0.8)},
	5: {"name": "diamond", "hp": 20, "drop": "diamond", "color": Color(0.4, 0.8, 1.0)}
}

@onready var tilemap: TileMapLayer = $TileMapLayer
@onready var player: CharacterBody2D = $Player
@onready var block_hp_bar = preload("res://scenes/entities/block_health_bar.tscn")
@onready var shop_menu_scene = preload("res://scenes/ui/shop_menu.tscn")
@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var shop_area: Area2D = $SurfaceShopArea
@onready var hud = $HUD

var active_hp_bars = {}
var current_shop = null
var max_generated_y = 2

func _ready() -> void:
	setup_tileset()
	generate_initial_chunks()
	player.on_dig_block.connect(_on_player_dig)
	
	canvas_modulate.color = Color(0.1, 0.1, 0.1, 1.0) # Darken scene

func _process(_delta: float) -> void:
	# Dynamic generation based on depth
	if GameManager.current_depth + 25 > max_generated_y:
		generate_rows_up_to(GameManager.current_depth + 25)
		
	if current_shop != null:
		return
		
	var overlaps = shop_area.get_overlapping_bodies()
	var near_shop = false
	for b in overlaps:
		if b == player:
			near_shop = true
			break
			
	if near_shop and Input.is_action_just_pressed("ui_up"):
		# Open shop
		current_shop = shop_menu_scene.instantiate()
		var cl = CanvasLayer.new()
		cl.layer = 10
		cl.add_child(current_shop)
		add_child(cl)
		current_shop.shop_closed.connect(func():
			cl.queue_free()
			current_shop = null
			hud.update_equipment_text()
		)

	# Open Inventory
	if Input.is_key_pressed(KEY_I) and current_shop == null:
		var inv = preload("res://scenes/ui/inventory_menu.tscn").instantiate()
		var cl = CanvasLayer.new()
		cl.layer = 10
		cl.add_child(inv)
		add_child(cl)
		current_shop = inv # Reuse current_shop var to block movement/other menus
		inv.closed.connect(func():
			cl.queue_free()
			current_shop = null
		)

func setup_tileset() -> void:
	var ts = TileSet.new()
	ts.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 1)
	# Basic square polygon for physics, centered at 0,0 for a 64x64 tile
	# But in Godot 4 TileData collisions, the points are relative to the center of the tile region.
	var poly = PackedVector2Array([
		Vector2(-32, -32), Vector2(32, -32),
		Vector2(32, 32), Vector2(-32, 32)
	])
	
	# We create an atlas with 6 tiles (0=empty, 1=dirt, 2=coal, 3=copper, 4=iron, 5=diamond)
	# Instead of an actual texture atlas, we'll draw colors via Godot's built-in shapes or placeholder.
	# But Godot 4 TileSetAtlasSource requires a Texture2D.
	# We'll generate an Image dynamically.
	var img = Image.create(TILE_SIZE * 6, TILE_SIZE, false, Image.FORMAT_RGBA8)
	for i in range(1, 6):
		var c = TILE_TYPES[i]["color"]
		for x in range(TILE_SIZE):
			for y in range(TILE_SIZE):
				img.set_pixel(i * TILE_SIZE + x, y, c)
	
	var texture = ImageTexture.create_from_image(img)
	var source = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	
	ts.add_source(source, 0)
	
	for i in range(1, 6):
		source.create_tile(Vector2i(i, 0))
		var tile_data = source.get_tile_data(Vector2i(i, 0), 0)
		tile_data.add_collision_polygon(0)
		tile_data.set_collision_polygon_points(0, 0, poly)
	
	tilemap.tile_set = ts

func generate_initial_chunks() -> void:
	generate_rows_up_to(CHUNK_HEIGHT * 2)

func generate_rows_up_to(target_y: int) -> void:
	if target_y <= max_generated_y:
		return
	for y in range(max_generated_y, target_y):
		if y >= MAX_DEPTH_TILES:
			break
		for x in range(-CHUNK_WIDTH, CHUNK_WIDTH):
			generate_tile(Vector2i(x, y))
	max_generated_y = target_y

func generate_tile(pos: Vector2i) -> void:
	var depth_m = pos.y
	# Use depth to determine probabilities
	var tile_id = 1 # default dirt
	var roll = randf()
	
	if depth_m < 100:
		if roll < 0.05: tile_id = 2 # 5% coal
	elif depth_m >= 100 and depth_m < 200:
		if roll < 0.05: tile_id = 2
		elif roll < 0.10: tile_id = 3 # 5% copper
	elif depth_m >= 200:
		if roll < 0.05: tile_id = 2
		elif roll < 0.10: tile_id = 3
		elif roll < 0.15: tile_id = 4 # 5% iron
		elif roll < 0.16: tile_id = 5 # 1% diamond
		
	tilemap.set_cell(pos, 0, Vector2i(tile_id, 0))
	var hp = TILE_TYPES[tile_id]["hp"]
	block_health[pos] = {"id": tile_id, "hp": hp, "max_hp": hp}

func _on_player_dig(target_world_pos: Vector2, power: int) -> void:
	var target_pos = tilemap.local_to_map(target_world_pos)
	print("Digging at world: ", target_world_pos, " -> map: ", target_pos, " exists: ", block_health.has(target_pos))
	if not block_health.has(target_pos):
		return # Empty block
	
	var block = block_health[target_pos]
	block.hp -= power
	
	# Update or Create UI
	if not active_hp_bars.has(target_pos):
		var bar = block_hp_bar.instantiate()
		add_child(bar)
		# Position bar visually above the block center
		bar.position = tilemap.map_to_local(target_pos) + Vector2(-32, -42) # Adjust offset slightly higher than center
		active_hp_bars[target_pos] = bar
		bar.setup(block.max_hp, block.hp)
	else:
		active_hp_bars[target_pos].update_health(block.hp)
	
	if block.hp <= 0:
		destroy_block(target_pos)

func destroy_block(pos: Vector2i) -> void:
	var block = block_health[pos]
	var drop = TILE_TYPES[block.id]["drop"]
	
	if drop != "":
		# Add to inventory
		var success = GameManager.add_item_to_inventory(drop)
		if not success:
			print("Inventory full!")
			# Just leave it or destroy... we'll just destroy for now
			# But actually wait, if inventory is full, we shouldn't lose the item, 
			# or maybe we can't dig? Let's just consume it and show warning.
	
	tilemap.erase_cell(pos)
	block_health.erase(pos)
	
	if active_hp_bars.has(pos):
		active_hp_bars[pos].queue_free()
		active_hp_bars.erase(pos)

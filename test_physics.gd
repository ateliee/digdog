extends SceneTree

func _init():
	var ts = TileSet.new()
	ts.tile_size = Vector2i(64,64)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	
	var poly = PackedVector2Array([Vector2(-32, -32), Vector2(32, -32), Vector2(32, 32), Vector2(-32, 32)])
	var source = TileSetAtlasSource.new()
	var img = Image.create(64*6, 64, false, Image.FORMAT_RGBA8)
	source.texture = ImageTexture.create_from_image(img)
	source.texture_region_size = Vector2i(64,64)
	ts.add_source(source, 0)
	
	source.create_tile(Vector2i(1,0))
	var tdata = source.get_tile_data(Vector2i(1,0), 0)
	tdata.add_collision_polygon(0)
	tdata.set_collision_polygon_points(0, 0, poly)
	
	var f = FileAccess.open("user://test_out.txt", FileAccess.WRITE)
	f.store_string("Count: " + str(ts.get_physics_layers_count()) + "\n")
	f.store_string("Points: " + str(tdata.get_collision_polygon_points(0, 0)) + "\n")
	f.close()
	quit()

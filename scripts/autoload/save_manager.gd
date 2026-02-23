extends Node

const SAVE_PATH = "user://savegame.save"

func save_game():
	var save_data = {
		"total_diamonds": GameManager.total_diamonds,
		"dig_speed_level": GameManager.dig_speed_level,
		"dig_power_level": GameManager.dig_power_level,
		"move_speed_level": GameManager.move_speed_level,
		"vision_range_level": GameManager.vision_range_level
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		return # No save file
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		var parse_result = JSON.parse_string(json_string)
		if parse_result is Dictionary:
			if parse_result.has("total_diamonds"):
				GameManager.total_diamonds = parse_result["total_diamonds"]
			if parse_result.has("dig_speed_level"):
				GameManager.dig_speed_level = parse_result["dig_speed_level"]
			if parse_result.has("dig_power_level"):
				GameManager.dig_power_level = parse_result["dig_power_level"]
			if parse_result.has("move_speed_level"):
				GameManager.move_speed_level = parse_result["move_speed_level"]
			if parse_result.has("vision_range_level"):
				GameManager.vision_range_level = parse_result["vision_range_level"]
		file.close()

func _ready():
	load_game()

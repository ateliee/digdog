extends ProgressBar

func setup(max_hp: int, current_hp: int) -> void:
	max_value = max_hp
	value = current_hp
	if current_hp >= max_hp:
		hide()
	else:
		show()

func update_health(current_hp: int) -> void:
	value = current_hp
	if value <= 0 or value >= max_value:
		hide()
	else:
		show()

extends Control

@onready var item_container = $Panel/ScrollContainer/VBoxContainer
@onready var close_btn = $Panel/CloseButton

signal closed

func _ready():
	close_btn.pressed.connect(_on_close)
	update_inventory()

func update_inventory():
	# Clear existing children
	for child in item_container.get_children():
		child.queue_free()
	
	# Group items by type to show counts
	var counts = {}
	for item in GameManager.current_inventory:
		if counts.has(item):
			counts[item] += 1
		else:
			counts[item] = 1
			
	if counts.is_empty():
		var lbl = Label.new()
		lbl.text = "Inventory is empty."
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_container.add_child(lbl)
		return
		
	# Create entry for each item type
	for item_id in counts.keys():
		var hbox = HBoxContainer.new()
		var name_lbl = Label.new()
		var count_lbl = Label.new()
		
		match item_id:
			"coal": name_lbl.text = tr("ITEM_COAL")
			"copper": name_lbl.text = tr("ITEM_COPPER")
			"iron": name_lbl.text = tr("ITEM_IRON")
			"diamond": name_lbl.text = tr("ITEM_DIAMOND")
			_: name_lbl.text = item_id.capitalize()
			
		count_lbl.text = "x" + str(counts[item_id])
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		hbox.add_child(name_lbl)
		hbox.add_child(count_lbl)
		item_container.add_child(hbox)

func _on_close():
	closed.emit()
	hide()

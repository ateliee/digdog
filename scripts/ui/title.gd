extends Control

@onready var start_btn: Button = $VBoxContainer/StartButton
@onready var continue_btn: Button = $VBoxContainer/ContinueButton
@onready var upgrade_btn: Button = $VBoxContainer/UpgradeButton

func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	upgrade_btn.pressed.connect(_on_upgrade_pressed)
	
	# Only show continue if depth > 0 or inventory handled
	if GameManager.current_depth <= 0 and GameManager.current_inventory.is_empty() and GameManager.coins == 0:
		continue_btn.disabled = true
	else:
		continue_btn.disabled = false

func _on_start_pressed() -> void:
	GameManager.reset_run()
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main.tscn")

func _on_upgrade_pressed() -> void:
	var shop = preload("res://scenes/ui/diamond_shop.tscn").instantiate()
	add_child(shop)
	shop.closed.connect(func(): shop.queue_free())

extends CanvasLayer

@onready var stamina_bar: ProgressBar = $Control/StaminaBar
@onready var stamina_label: Label = $Control/StaminaBar/StaminaLabel
@onready var coin_label: Label = $Control/CoinLabel
@onready var depth_label: Label = $Control/DepthLabel
@onready var equip_label: Label = $Control/EquipLabel
@onready var inventory_label: Label = $Control/InventoryLabel
@onready var warn_label: Label = $Control/WarnLabel

func _ready() -> void:
	GameManager.stamina_changed.connect(_on_stamina_changed)
	GameManager.coins_changed.connect(_on_coins_changed)
	GameManager.depth_changed.connect(_on_depth_changed)
	GameManager.inventory_changed.connect(_on_inventory_changed)
	
	_on_stamina_changed(GameManager.current_stamina, GameManager.max_stamina)
	_on_coins_changed(GameManager.coins)
	_on_depth_changed(GameManager.current_depth)
	_on_inventory_changed(GameManager.current_inventory.size(), GameManager.max_inventory)
	
	update_equipment_text()

func _on_stamina_changed(val: int, max_val: int) -> void:
	stamina_bar.max_value = max_val
	stamina_bar.value = val
	stamina_label.text = tr("UI_STAMINA").format({"val": str(val) + "/" + str(max_val)})
	
	if val <= max_val * 0.2:
		warn_label.show()
	else:
		warn_label.hide()

func _on_coins_changed(val: int) -> void:
	coin_label.text = tr("UI_COINS").format({"val": str(val)})

func _on_depth_changed(val: int) -> void:
	depth_label.text = tr("UI_DEPTH").format({"val": str(val)})

func _on_inventory_changed(cur: int, maxi: int) -> void:
	inventory_label.text = tr("UI_INVENTORY").format({"cur": str(cur), "max": str(maxi)})

func update_equipment_text() -> void:
	equip_label.text = "Lv." + str(GameManager.dig_power_level) + " Pickaxe\nSpd Lv." + str(GameManager.dig_speed_level)

extends Node2D

@onready var player = get_parent().get_node("Player")

var box_contents = []
var syrup_textures = {}
var topping_textures = {}
var donut_slots = []


func _ready():
	print("Table ready!")
	syrup_textures["strawberry"] = load("res://assets/Strawberry syrup overlay.png")
	syrup_textures["chocolate"] = load("res://assets/Chocolate syrup overlay.png")
	syrup_textures["caramel"] = load("res://assets/Cream syrup overlay.png")
	topping_textures["marshmallow"] = load("res://assets/Marshmallow topping overlay.png")
	topping_textures["sprinkles"] = load("res://assets/Sprinkles topping overlay.png")
	topping_textures["oreo"] = load("res://assets/Oreo topping overlay.png")

	donut_slots = [
		$TakeOutBox/DonutSlot1,
		$TakeOutBox/DonutSlot2,
		$TakeOutBox/DonutSlot3,
		$TakeOutBox/DonutSlot4,
		$TakeOutBox/DonutSlot5,
		$TakeOutBox/DonutSlot6
	]

	# Force all slots to be hidden at start
	for slot in donut_slots:
		slot.visible = false
		slot.z_index = 5  # make sure they render on top


func update_donut_visual():
	print("=== UPDATE DONUT VISUAL CALLED ===")
	if not has_node("DonutBase/SyrupOverlay"):
		print("ERROR: SyrupOverlay not found!")
		return
	if not has_node("DonutBase/ToppingOverlay"):
		print("ERROR: ToppingOverlay not found!")
		return
	if player.selected_syrup != "":
		$DonutBase/SyrupOverlay.texture = syrup_textures[player.selected_syrup]
		$DonutBase/SyrupOverlay.visible = true
	if player.selected_topping != "":
		$DonutBase/ToppingOverlay.texture = topping_textures[player.selected_topping]
		$DonutBase/ToppingOverlay.visible = true


func _on_syrup_strawberry_pressed():
	player.select_syrup("strawberry")
	update_donut_visual()
	get_node("/root/Main/SyrupClick").play()

func _on_syrup_chocolate_pressed():
	player.select_syrup("chocolate")
	update_donut_visual()
	get_node("/root/Main/SyrupClick").play()

func _on_syrup_caramel_pressed():
	player.select_syrup("caramel")
	update_donut_visual()
	get_node("/root/Main/SyrupClick").play()

func _on_topping_marshmallow_pressed():
	player.select_topping("marshmallow")
	update_donut_visual()
	get_node("/root/Main/ToppingClick").play()

func _on_topping_sprinkles_pressed():
	player.select_topping("sprinkles")
	update_donut_visual()
	get_node("/root/Main/ToppingClick").play()

func _on_topping_oreo_pressed():
	player.select_topping("oreo")
	update_donut_visual()
	get_node("/root/Main/ToppingClick").play()

func _on_donut_box_pressed():
	if player.donut_count >= player.max_donuts:
		print("Take-out box is full!")
		return
	$DonutBase.visible = true
	$DonutBase/SyrupOverlay.visible = false
	$DonutBase/ToppingOverlay.visible = false
	get_node("/root/Main/DonutPickup").play()
	print("Grabbed a plain donut!")

func _on_take_out_box_pressed():
	if player.selected_syrup == "" or player.selected_topping == "":
		print("Pick a syrup AND topping first!")
		return

	# Save selections BEFORE place_donut() clears them
	var chosen_syrup = player.selected_syrup
	var chosen_topping = player.selected_topping

	var donut = {
		"syrup": chosen_syrup,
		"topping": chosen_topping
	}
	box_contents.append(donut)
	player.place_donut()  # this clears selected_syrup and selected_topping

	# Show finished donut in next available slot
	var slot_index = box_contents.size() - 1
	if slot_index < donut_slots.size():
		var slot = donut_slots[slot_index]
		slot.visible = true

		# Apply syrup overlay using saved variables
		var syrup_overlay = slot.get_node("SyrupOverlay")
		syrup_overlay.texture = syrup_textures[chosen_syrup]
		syrup_overlay.visible = true

		# Apply topping overlay using saved variables
		var topping_overlay = slot.get_node("ToppingOverlay")
		topping_overlay.texture = topping_textures[chosen_topping]
		topping_overlay.visible = true

		print("Slot " + str(slot_index) + " showing: " + chosen_syrup + " + " + chosen_topping)

	# Reset work area
	if has_node("DonutBase"):
		$DonutBase.visible = false
		if has_node("DonutBase/SyrupOverlay"):
			$DonutBase/SyrupOverlay.visible = false
		if has_node("DonutBase/ToppingOverlay"):
			$DonutBase/ToppingOverlay.visible = false

	print("Box contents so far:")
	for d in box_contents:
		print("  - " + d["syrup"] + " + " + d["topping"])

func submit_order():
	if box_contents.size() == 0:
		print("The box is empty!")
		return

	# Send to customer to check — don't clear box yet
	# Box only clears if order is CORRECT (handled in customer_happy())
	get_parent().get_node("CustomerScene").check_order(box_contents)

func _on_syrup_bottle_strawberry_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_syrup_strawberry_pressed()

func _on_syrup_bottle_chocolate_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_syrup_chocolate_pressed()

func _on_syrup_bottle_caramel_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_syrup_caramel_pressed()

func _on_topping_marshmallow_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_topping_marshmallow_pressed()

func _on_topping_sprinkles_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_topping_sprinkles_pressed()

func _on_topping_oreo_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_topping_oreo_pressed()

func _on_donut_box_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_donut_box_pressed()

func _on_take_out_box_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed:
		_on_take_out_box_pressed()


func _on_take_out_box_2_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	pass # Replace with function body.


func _on_trash_can_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		_on_trash_can_pressed()


func _on_trash_can_pressed():
	if box_contents.size() == 0:
		print("Box is already empty!")
		if has_node("/root/Main/HUD/FeedbackLabel"):
			get_node("/root/Main/HUD/FeedbackLabel").text = ""
			await get_tree().create_timer(1.5).timeout
			get_node("/root/Main/HUD/FeedbackLabel").text = ""
		return

	# Remove the last donut added
	var removed = box_contents.pop_back()
	player.donut_count -= 1

	# Hide the last visible slot
	var slot_index = box_contents.size()
	if slot_index < donut_slots.size():
		donut_slots[slot_index].visible = false
		donut_slots[slot_index].get_node("SyrupOverlay").visible = false
		donut_slots[slot_index].get_node("ToppingOverlay").visible = false

	print("Removed donut: " + removed["syrup"] + " + " + removed["topping"])

	# Shake the take out box!
	shake_take_out_box()

	if has_node("/root/Main/HUD/FeedbackLabel"):
		get_node("/root/Main/HUD/FeedbackLabel").text = ""
		await get_tree().create_timer(1.5).timeout
		get_node("/root/Main/HUD/FeedbackLabel").text = ""

	if has_node("/root/Main/TrashSound"):
		get_node("/root/Main/TrashSound").play()

func shake_take_out_box():
	var original_pos = $TakeOutBox.position
	var shake_amount = 8.0
	var shake_speed = 0.05

	# Shake left and right 5 times
	for i in range(5):
		$TakeOutBox.position.x = original_pos.x + shake_amount
		await get_tree().create_timer(shake_speed).timeout
		$TakeOutBox.position.x = original_pos.x - shake_amount
		await get_tree().create_timer(shake_speed).timeout

	# Reset back to original position
	$TakeOutBox.position = original_pos

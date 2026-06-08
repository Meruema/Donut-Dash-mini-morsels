extends Node2D

var syrups = ["strawberry", "chocolate", "caramel"]
var toppings = ["marshmallow", "sprinkles", "oreo"]

var current_order = []
var donut_count = 0
var is_waiting = false
var timer_max = 10.0

# Customer types
var customer_types = ["man", "girl", "kid"]
var current_customer_type = "man"


func _ready():
	print("Customer scene ready!")


func new_customer():
	print("New customer arriving!")
	is_waiting = true
	current_order = []

	current_customer_type = customer_types[randi() % customer_types.size()]
	print("Customer type: " + current_customer_type)

	get_node("CustomerCharacter").visible = true
	get_node("OrderBubble").visible = true
	get_node("OrderTimerBar").visible = true

	play_animation("idle")

	# Play pabili sound based on customer type
	match current_customer_type:
		"man":  $PabiliMan.play()
		"girl": $PabiliGirl.play()
		"kid":  $PabiliKid.play()

	generate_order()
	start_timer()

func play_animation(state):
	# Play the right animation based on customer type
	if current_customer_type == "man":
		$CustomerCharacter.play(state)
	elif current_customer_type == "girl":
		$CustomerCharacter.play("girl_" + state)
	elif current_customer_type == "kid":
		$CustomerCharacter.play("kid_" + state)


func get_max_donuts():
	var current_round = get_parent().current_round
	match current_round:
		1: return 2
		2: return 3
		3: return 4
		4: return 5
		_: return 6


func get_time_per_donut():
	var current_round = get_parent().current_round
	match current_round:
		1: return 6
		2: return 5.5
		3: return 5
		4: return 4.5
		5: return 4.5
		6: return 4
		7: return 3.5
		_: return 3


func generate_order():
	current_order = []
	var max_donuts = get_max_donuts()
	donut_count = randi_range(1, max_donuts)

	for i in range(donut_count):
		var donut = {
			"syrup": syrups[randi() % syrups.size()],
			"topping": toppings[randi() % toppings.size()]
		}
		current_order.append(donut)

	print("Customer wants " + str(donut_count) + " donut(s):")
	for donut in current_order:
		print("  - " + donut["syrup"] + " + " + donut["topping"])

	update_order_bubble()


func update_order_bubble():
	print("Updating bubble with icons...")

	if not has_node("OrderBubble/DonutGrid"):
		print("ERROR: DonutGrid not found!")
		return

	var grid = $OrderBubble/DonutGrid

	for child in grid.get_children():
		child.queue_free()

	await get_tree().process_frame

	var donut_icon_scene = load("res://donut_icon.tscn")
	var columns = 3
	var icon_spacing_x = 80
	var icon_spacing_y = 80

	var total_icons = current_order.size()
	var icons_in_row = min(total_icons, columns)
	var start_x = -((icons_in_row - 1) * icon_spacing_x) / 2
	var start_y = -((ceil(float(total_icons) / float(columns)) - 1) * icon_spacing_y) / 2

	for i in range(current_order.size()):
		var icon = donut_icon_scene.instantiate()
		grid.add_child(icon)
		var col = i % columns
		var row = i / columns
		icon.position.x = start_x + col * icon_spacing_x
		icon.position.y = start_y + row * icon_spacing_y
		icon.setup(current_order[i]["syrup"], current_order[i]["topping"])


func start_timer():
	timer_max = get_time_per_donut() * donut_count
	$CustomerTimer.wait_time = timer_max
	$CustomerTimer.start()
	print("Timer started! Duration: " + str(timer_max))
	$OrderTimerBar.scale.x = 0.62
	$OrderTimerBar.scale.y = 0.305


func _process(_delta):
	if is_waiting and $CustomerTimer.time_left > 0:
		var ratio = $CustomerTimer.time_left / timer_max
		$OrderTimerBar.scale.x = clamp(ratio * 0.62, 0.0, 0.62)


func _on_customer_timer_timeout():
	print("TIMER TIMEOUT CALLED")
	if is_waiting:
		customer_left_angry()


func customer_happy():
	is_waiting = false
	$CustomerTimer.stop()
	$OrderTimerBar.scale.x = 0.62
	play_animation("happy")

	# Play happy sound based on customer type
	match current_customer_type:
		"man":  $HappyMan.play()
		"girl": $HappyGirl.play()
		"kid":  $HappyKid.play()

	print("Customer is happy!")

	# Clear the box
	get_node("/root/Main/TableScene").box_contents = []
	get_node("/root/Main/TableScene").player.clear_box()

	var table = get_node("/root/Main/TableScene")
	for slot in table.donut_slots:
		slot.visible = false
		slot.get_node("SyrupOverlay").visible = false
		slot.get_node("ToppingOverlay").visible = false

	await get_tree().create_timer(1.0).timeout
	hide_customer()
	get_parent().customer_served()


func customer_left_angry():
	is_waiting = false
	$CustomerTimer.stop()
	$OrderTimerBar.scale.x = 0.0
	play_animation("angry")
	if has_node("/root/Main/CustomerAngry"):
		get_node("/root/Main/CustomerAngry").play()
	print("Customer left angry!")
	await get_tree().create_timer(1.0).timeout
	hide_customer()
	get_parent().customer_left()


func show_wrong_order():
	print("Wrong order submitted!")
	play_animation("angry")
	if has_node("/root/Main/CustomerAngry"):
		get_node("/root/Main/CustomerAngry").play()
	get_node("/root/Main/TableScene").shake_take_out_box()
	await get_tree().create_timer(1.0).timeout
	if is_waiting:
		play_animation("idle")



func hide_customer():
	$CustomerCharacter.visible = false
	$OrderBubble.visible = false
	$OrderTimerBar.visible = false
	if has_node("OrderBubble/DonutGrid"):
		for child in $OrderBubble/DonutGrid.get_children():
			child.queue_free()
	print("Customer hidden!")


func check_order(player_order):
	if player_order.size() != current_order.size():
		print("Wrong number of donuts!")
		show_wrong_order()
		return

	var remaining = player_order.duplicate()
	for ordered_donut in current_order:
		var found = false
		for i in range(remaining.size()):
			if remaining[i]["syrup"] == ordered_donut["syrup"] and \
			   remaining[i]["topping"] == ordered_donut["topping"]:
				remaining.remove_at(i)
				found = true
				break
		if not found:
			print("Missing donut: " + ordered_donut["syrup"] + " + " + ordered_donut["topping"])
			show_wrong_order()
			return

	customer_happy()

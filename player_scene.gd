extends Area2D

# These variables track what the player is currently building
var selected_syrup = ""      # stores which syrup was tapped (e.g. "chocolate")
var selected_topping = ""    # stores which topping was tapped (e.g. "oreo")
var donut_count = 0          # how many donuts are in the take-out box
var max_donuts = 6           # take-out box limit


# _ready() runs when the Player scene loads
func _ready():
	print("Player ready!")


# This function runs when the player taps a syrup bottle
# Call this from the syrup bottle nodes
func select_syrup(syrup_name):
	selected_syrup = syrup_name
	print("Syrup selected: " + syrup_name)


# This function runs when the player taps a topping
# Call this from the topping nodes
func select_topping(topping_name):
	selected_topping = topping_name
	print("Topping selected: " + topping_name)


# This function places the finished donut into the take-out box
func place_donut():
	# Check if the player picked both a syrup and a topping
	if selected_syrup == "" or selected_topping == "":
		print("Pick a syrup AND a topping first!")
		return

	# Check if the take-out box is full
	if donut_count >= max_donuts:
		print("Take-out box is full!")
		return

	# If all good, add the donut
	donut_count += 1
	print("Donut added! Syrup: " + selected_syrup + " | Topping: " + selected_topping)
	print("Donuts in box: " + str(donut_count) + " / " + str(max_donuts))

	# Reset selections for the next donut
	selected_syrup = ""
	selected_topping = ""


# This function clears the take-out box after handing it to the customer
func clear_box():
	donut_count = 0
	print("Take-out box cleared!")

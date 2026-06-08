extends Node2D

var syrup_textures = {}
var topping_textures = {}

func _ready():
	syrup_textures["strawberry"] = load("res://assets/Strawberry syrup overlay.png")
	syrup_textures["chocolate"] = load("res://assets/Chocolate syrup overlay.png")
	syrup_textures["caramel"] = load("res://assets/Cream syrup overlay.png")
	topping_textures["marshmallow"] = load("res://assets/Marshmallow topping overlay.png")
	topping_textures["sprinkles"] = load("res://assets/Sprinkles topping overlay.png")
	topping_textures["oreo"] = load("res://assets/Oreo topping overlay.png")

	# Set scale small enough to fit in bubble
	$DonutSprite.scale = Vector2(0.6, 0.6)
	$SyrupSprite.scale = Vector2(0.6, 0.6)
	$ToppingSprite.scale = Vector2(0.6, 0.6)

	# Hide overlays by default
	$SyrupSprite.visible = false
	$ToppingSprite.visible = false


func setup(syrup, topping):
	$SyrupSprite.texture = syrup_textures[syrup]
	$SyrupSprite.visible = true
	$ToppingSprite.texture = topping_textures[topping]
	$ToppingSprite.visible = true

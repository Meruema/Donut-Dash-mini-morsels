extends Node2D

var score = 0
var current_round = 1
var customers_served = 0
var total_customers = 10
var current_customer = 0


func _ready():
	print("Game Started!")
	update_hud()
	# Play lobby music when game opens
	$LobbyMusic.play()


func update_hud():
	$HUD/ScoreLabel.text = str(score)
	$HUD/RoundLabel.text = "Round " + str(current_round)
	$HUD/CustomerCountLabel.text = str(current_customer) + " / " + str(total_customers)


func start_game():
	print("start_game called!")
	score = 0
	current_round = 1
	customers_served = 0
	current_customer = 0
	update_hud()
	$HUD.hide_message()

	# Switch from lobby to game music
	$LobbyMusic.stop()
	$GameMusic.play()

	print("Game is now running!")
	next_customer()


func next_customer():
	if current_customer >= total_customers:
		round_complete()
		return

	current_customer += 1
	update_hud()
	print("Customer " + str(current_customer) + " arriving!")
	$CustomerScene.new_customer()


func customer_served():
	score += 10
	customers_served += 1
	print("Customer served! Score: " + str(score))
	update_hud()

	# 3 seconds gap — customer is hidden during this time
	await get_tree().create_timer(3.0).timeout
	next_customer()


func round_complete():
	print("Round " + str(current_round) + " complete!")

	# Check if we just finished round 10
	if current_round >= 10:
		game_over()
		return

	# Otherwise move to next round
	current_round += 1
	customers_served = 0
	current_customer = 0

	# Make timer faster each round
	$CustomerScene.timer_max = max(2.0, 10.0 - current_round)

	$HUD/Message.text = "Round Clear!"
	update_hud()
	print("Starting round " + str(current_round))

	await get_tree().create_timer(2.0).timeout
	$HUD/Message.text = ""
	next_customer()


func game_over():
	print("Game Over! Final score: " + str(score))
	# Stop everything
	$CustomerScene.is_waiting = false
	$CustomerScene.get_node("CustomerTimer").stop()
	$CustomerScene.hide_customer()
	$HUD.show_game_over(score)

func customer_left():
	# No score added — customer left angry
	customers_served += 1
	print("Customer left angry — no score!")
	update_hud()

	await get_tree().create_timer(3.0).timeout
	next_customer()
	
func _input(event):
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if $LobbyMusic and not $LobbyMusic.playing:
			$LobbyMusic.play()

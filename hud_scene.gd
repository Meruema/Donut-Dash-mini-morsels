extends CanvasLayer

var is_paused = false
var pause_icon = preload("res://assets/pause_icon.png")
var play_icon = preload("res://assets/play_icon.png")


func _ready():
	$Message.text = ""
	$StartButton.visible = true
	$SubmitButton.visible = false
	$PauseButton.visible = false
	print("HUD ready!")


func update_score(new_score):
	$ScoreLabel.text = "Score: " + str(new_score)


func update_round(round_number):
	$RoundLabel.text = "Round " + str(round_number)


func update_customer_count(current, total):
	$CustomerCountLabel.text = str(current) + " / " + str(total)


func show_message(text):
	$Message.text = text
	print("Message shown: " + text)


func hide_message():
	$Message.text = ""


func _on_start_button_pressed():
	$StartButton.visible = false
	$SubmitButton.visible = true
	$PauseButton.visible = true
	show_message("Go!")
	print("Game started from HUD!")
	get_tree().get_root().get_node("Main").start_game()


func _on_submit_button_pressed():
	print("Submit button pressed!")
	get_tree().get_root().get_node("Main/SubmitBell").play()
	get_tree().get_root().get_node("Main").get_node("TableScene").submit_order()


func _on_pause_button_pressed():
	if is_paused:
		resume_game()
	else:
		pause_game()


func pause_game():
	is_paused = true
	$PauseButton.icon = play_icon
	$PauseOverlay.visible = true
	get_tree().paused = true
	print("Game paused!")


func resume_game():
	is_paused = false
	$PauseButton.icon = pause_icon
	$PauseOverlay.visible = false
	get_tree().paused = false
	print("Game resumed!")


func show_game_over(final_score):
	$SubmitButton.visible = false
	$PauseButton.visible = false
	$ScoreLabel.visible = false
	$RoundLabel.visible = false
	$CustomerCountLabel.visible = false
	$GameOverScreen.visible = true
	$GameOverScreen/FinalScoreLabel.text = str(final_score)


func _on_play_again_button_pressed():
	$GameOverScreen.visible = false
	$ScoreLabel.visible = true
	$RoundLabel.visible = true
	$CustomerCountLabel.visible = true
	$StartButton.visible = true
	is_paused = false
	get_tree().paused = false
	get_tree().get_root().get_node("Main").start_game()

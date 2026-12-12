extends CanvasLayer

@onready var root = $".."
@onready var hud = $HUD
@onready var timeLabel = $HUD/HBoxContainer/TimeLabel
@onready var gameTimer = $"../GameTimer"
@onready var pauseMenu = $PauseMenu
@onready var gameOverScreen = $GameOverScreen
@onready var gameOverReason = $GameOverScreen/CenterContainer/VBoxContainer/ReasonLabel
@onready var victoryScreen = $VictoryScreen

var prevMouseMode: Input.MouseMode = Input.MOUSE_MODE_HIDDEN
var prevShowMouseSprite: bool = true

func _ready() -> void:
	hud.show()
	pauseMenu.hide()
	gameOverScreen.hide()
	victoryScreen.hide()

func _process(_delta: float) -> void:
	if root.isGameOver or root.isVictory or Global.currentScene != "room" or Global.inMomMinigame:
		hud.hide()
		return
	hud.show()
	var secsLeft: int = ceili(gameTimer.time_left)
	var mins: int = secsLeft / 60
	var secs: int = secsLeft % 60
	timeLabel.text = "TIME: %02d:%02d" % [mins, secs]

func _input(event: InputEvent) -> void:
	if root.isGameOver or root.isVictory:
		return
	if event.is_action_pressed("escape"):
		if get_tree().paused:
			setPaused(false)
			get_viewport().set_input_as_handled()
		elif canPause():
			setPaused(true)
			get_viewport().set_input_as_handled()

func canPause() -> bool:
	if root.isSwitchingScene or Global.inMomMinigame:
		return false
	if root.roomScene.currentRoom == "cabinet" or root.roomScene.isTurning:
		return false
	if Global.currentScene == "gameboy" and Global.player != null and not Global.player.canMove:
		return false
	return true

func setPaused(paused: bool) -> void:
	if paused:
		prevMouseMode = Input.mouse_mode
		prevShowMouseSprite = Global.showMouseSprite
		get_tree().paused = true
		pauseMenu.show()
		Global.showMouseSprite = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Input.set_custom_mouse_cursor(null)
	else:
		get_tree().paused = false
		pauseMenu.hide()
		Global.showMouseSprite = prevShowMouseSprite
		Input.mouse_mode = prevMouseMode

func showGameOver(reason: String) -> void:
	pauseMenu.hide()
	gameOverReason.text = reason
	gameOverScreen.show()
	Global.showMouseSprite = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Input.set_custom_mouse_cursor(null)

func showVictory() -> void:
	pauseMenu.hide()
	victoryScreen.show()
	Global.showMouseSprite = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Input.set_custom_mouse_cursor(null)

func _on_resume_button_pressed() -> void:
	setPaused(false)

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	Global.resetState()
	get_tree().reload_current_scene()

func _on_title_button_pressed() -> void:
	get_tree().paused = false
	Global.resetState()
	get_tree().change_scene_to_file("res://Scenes/title_screen.tscn")

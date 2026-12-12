extends Node

@onready var canvas = $Flash
@onready var colorRect = $Flash/ColorRect
@onready var roomScene = $"3d_room"
@onready var gameboyScene = $gameboy
@onready var vignette = $Vignette/ColorRect
@onready var panicIntensityShader = $CanvasLayer/PanicIntensityShader

@onready var gameboycam: Camera2D = get_node("gameboy/Camera2D")
@onready var roomcam: Camera2D = get_node("3d_room/Camera2D")

@onready var momTimer = $MomTimer
@onready var teethJumpscareContainer = $Dad/CanvasLayer
@onready var eyeJumpscare = $Mom/CanvasLayer/EyeJumpscare
@onready var teethJumpscare = $Dad/CanvasLayer/TeethJumpscare

@onready var shadMaterial: ShaderMaterial
@onready var panicMaterial: ShaderMaterial
@onready var audio = $Scream
@onready var footsteps = $Footsteps
@onready var dadScream = $DadScream

@onready var uiOverlay = $UI

var isSwitchingScene: bool = false
var isGameOver: bool = false
var isVictory: bool = false
var dadAttacking: bool = false

signal open
signal close
signal startMomMinigame

# called when the node enters the scene tree for the first time.
func _ready() -> void:
	eyeJumpscare.hide()
	teethJumpscare.hide()
	teethJumpscareContainer.hide()
	panicMaterial = panicIntensityShader.material as ShaderMaterial
	panicMaterial.set_shader_parameter("intensity", 0.1)
	shadMaterial = vignette.material as ShaderMaterial
	shadMaterial.set_shader_parameter("alpha", 0.6)
	self.close.connect(roomScene.closeGameboy)
	Global.currentRoom = Global.rooms.hallway
	gameboyScene.hide()
	canvas.show()
	colorRect.modulate.a = 0
	roomcam.make_current()
	
func _input(event: InputEvent) -> void:
	if isGameOver or isVictory or isSwitchingScene: return
	if roomScene.currentRoom == "cabinet" or roomScene.isTurning: return
	if Global.inMomMinigame: return
	
	if Global.currentScene == "room" && event.is_action_pressed("switch_scenes"):
		isSwitchingScene = true
		self.open.emit()
		await roomScene.openGameboy()
		
		if isGameOver or isVictory or Global.inMomMinigame:
			isSwitchingScene = false
			return
		
		if Global.reopen:
			Global.reopenSignal.emit(Global.reopen)
		
		Global.currentScene = "gameboy"
		shadMaterial.set_shader_parameter("alpha", 0.8)
		gameboyScene.show()
		roomScene.hide()
		gameboycam.make_current()
		flash()
		isSwitchingScene = false
	elif Global.currentScene == "gameboy" && event.is_action_pressed("switch_scenes"):
		isSwitchingScene = true
		Global.currentScene = "room"
		shadMaterial.set_shader_parameter("alpha", 0.6)
		gameboyScene.hide()
		roomScene.show()
		roomcam.make_current() 
		flash()
		self.close.emit()
		isSwitchingScene = false
		
func fetchCorrectRoom() -> void:
	pass

func flash():
	colorRect.modulate.a = 1.0
	colorRect.move_to_front()
	var tween = create_tween()
	tween.tween_property(colorRect, "modulate:a", 0.0, 1.5)

# called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if isGameOver or isVictory: return
	if Global.sanity > 90.0:
		Global.sanity = 90.0
	if Global.sanity <= 0:
		triggerGameOver(eyeJumpscare, true, "YOU LOST YOUR SANITY")
		return
	changePanic()
	if Global.currentScene == "room":
		Input.set_custom_mouse_cursor(null)

func jumpscare(sprite: Sprite2D, playDefaultAudio: bool = true) -> void:
	if playDefaultAudio:
		audio.play()
	sprite.show()
	sprite.apply_shake()

func stopAllTimers() -> void:
	$DadTimer.stop()
	$MomTimer.stop()
	$SanityTimer.stop()
	$GameTimer.stop()

func triggerGameOver(sprite: Sprite2D, playDefaultAudio: bool = true, reason: String = "CAUGHT") -> void:
	if isGameOver or isVictory: return
	isGameOver = true
	Global.inMomMinigame = false
	stopAllTimers()
	Global.jumpscare.emit()
	jumpscare(sprite, playDefaultAudio)
	await get_tree().create_timer(1.5).timeout
	audio.stop()
	dadScream.stop()
	$Breathing.stop()
	if $GameOverSfx.stream:
		$GameOverSfx.play()
	uiOverlay.showGameOver(reason)

func playEyeScareSfx() -> void:
	if isGameOver or isVictory or not $EyeScareSfx.stream:
		return
	$EyeScareSfx.play(randf_range(0.0, 15.0))
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid($EyeScareSfx):
		$EyeScareSfx.stop()
	
func _on_mom_timer_timeout() -> void:
	if isGameOver or isVictory: return
	jumpscare(eyeJumpscare)
	Global.inMomMinigame = true
	startMomMinigame.emit()
	Global.jumpscare.emit()
	
	await get_tree().create_timer(1.0).timeout
	if isGameOver or isVictory: return
	roomScene.currentRoom = "window"

	Global.currentScene = "room"
	gameboyScene.hide()
	roomScene.show()
	roomcam.make_current() 
	flash()
	eyeJumpscare.hide()
	audio.stop()
	Global.sanity -= 30
	
func changePanic() -> void:
	var panicIntensity: float = (100.0 - Global.sanity) / 100.0
	panicMaterial.set_shader_parameter("intensity", panicIntensity)


func _on_sanity_timer_timeout() -> void:
	if isGameOver or isVictory: return
	Global.sanity -= Global.eyeAmount
	if Global.currentScene == "gameboy":
		Global.sanity += 2


func _on_dad_timer_timeout() -> void:
	if isGameOver or isVictory or Global.inMomMinigame or dadAttacking:
		return
	dadAttacking = true
	footsteps.play()
	Global.jumpscare.emit()
	await get_tree().create_timer(4).timeout
	dadAttacking = false
	
	if isGameOver or isVictory: return
	if roomScene.currentRoom != "cabinet":
		dadScream.play()
		teethJumpscareContainer.show()
		triggerGameOver(teethJumpscare, false, "CAUGHT BY DAD")
		

func _on_game_timer_timeout() -> void:
	if isGameOver or isVictory: return
	isVictory = true
	Global.inMomMinigame = false
	stopAllTimers()
	Global.jumpscare.emit()
	audio.stop()
	dadScream.stop()
	footsteps.stop()
	$Breathing.stop()
	eyeJumpscare.hide()
	teethJumpscare.hide()
	teethJumpscareContainer.hide()
	uiOverlay.showVictory()

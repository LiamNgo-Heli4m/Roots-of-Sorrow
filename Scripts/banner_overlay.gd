extends Area2D

@onready var overlay = $"../SelectOverlay"
@onready var UIcanvaslayer = $"../../UI"
@onready var isPlayerIn = false
@onready var isSewing = false 
var bannergame: Node2D
const sewing = preload("res://Scenes/banner_game.tscn")

var tween: Tween

signal onBannerTaskClose(isPainting: bool)
signal onBannerTaskOpen

func _ready() -> void:
	overlay.modulate.a = 0
	bannergame = sewing.instantiate()
	self.onBannerTaskClose.connect(bannergame.playClosingAnim)
	self.onBannerTaskOpen.connect(bannergame.playOpeningAnim)
	Global.jumpscare.connect(hideOnJumpscare)
	Global.reopenSignal.connect(reopen)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("escape") and isSewing and not bannergame.isTweening:
		if Global.currentScene == "room": return
		self.onBannerTaskClose.emit()
		isSewing = false
		Global.player.canMove = true
	
	if Input.is_action_just_pressed("interact") and isPlayerIn and not bannergame.isTweening:
		if Global.currentScene == "room" or isSewing: return 
		if tween and tween.is_running():
			tween.kill()
			
		if UIcanvaslayer.get_child_count() <= 0:
			UIcanvaslayer.add_child(bannergame)
		bannergame.show()
		self.onBannerTaskOpen.emit(bannergame.isPainting if bannergame else true)
		Global.player.canMove = false
		isSewing = true

func hideOnJumpscare() -> void:
	if isSewing:
		Global.reopen = "banner"
		bannergame.hide()
		bannergame.isPlayingBannerGame = false
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		Global.showMouseSprite = true

func reopen(room: String) -> void:
	if room == "banner":
		bannergame.show()
		bannergame.isPlayingBannerGame = true
		Global.showMouseSprite = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Global.reopen = null
	

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		isPlayerIn = true
		overlay.move_to_front()
		tween = create_tween()
		tween.tween_property(overlay, "modulate:a", 1.0, 0.25)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		isPlayerIn = false
		overlay.move_to_front()
		tween = create_tween()
		tween.tween_property(overlay, "modulate:a", 0.0, 0.25)

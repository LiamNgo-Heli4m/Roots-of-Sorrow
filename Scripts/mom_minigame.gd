extends CanvasLayer

@onready var progressbar = $ProgressBar
@onready var hover = $Hover
@onready var gameboy = $"../Gameboy"
@onready var gameboyAnim = $"../AnimationPlayer"
var mouseInArea = false
var progressbarValueChangeAmount = 0.2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	progressbar.hide()
	hover.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Global.inMomMinigame:
		var step = progressbarValueChangeAmount * delta * 60.0
		progressbarValueChangeAmount += 0.0001 * delta * 60.0
		progressbar.show()
		hover.show()
		progressbar.value -= step
		if mouseInArea:
			progressbar.value += step * 2.0

func _on_control_mouse_entered() -> void:
	mouseInArea = true


func _on_control_mouse_exited() -> void:
	mouseInArea = false

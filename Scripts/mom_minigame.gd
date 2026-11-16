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
		progressbarValueChangeAmount += 0.0001
		progressbar.show()
		hover.show()
		progressbar.value -= progressbarValueChangeAmount
		if mouseInArea:
			progressbar.value += progressbarValueChangeAmount * 2

func _on_control_mouse_entered() -> void:
	mouseInArea = true


func _on_control_mouse_exited() -> void:
	mouseInArea = false

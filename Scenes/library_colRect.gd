extends ColorRect


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.jumpscare.connect(hideOnJumpscare)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func hideOnJumpscare():
	self.modulate.a = 0
	

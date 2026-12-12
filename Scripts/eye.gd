extends TextureButton

@export var scareDuration: float = 0.5
var isHovered: bool = false
var hoverTime: float = 0.0
var isScared: bool = false

# called when the node enters the scene tree for the first time.
func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

# called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if isScared:
		return
	if isHovered:
		hoverTime += delta
		modulate.a = clamp(1.0 - (hoverTime / scareDuration) * 0.6, 0.4, 1.0)
		if hoverTime >= scareDuration:
			isScared = true
			Global.eyeAmount = max(Global.eyeAmount - 1, 0)
			if get_tree().current_scene and get_tree().current_scene.has_method("playEyeScareSfx"):
				get_tree().current_scene.playEyeScareSfx()
			queue_free()
	elif hoverTime > 0.0:
		hoverTime = max(hoverTime - delta * 2.0, 0.0)
		modulate.a = clamp(1.0 - (hoverTime / scareDuration) * 0.6, 0.4, 1.0)

func _on_mouse_entered() -> void:
	isHovered = true

func _on_mouse_exited() -> void:
	isHovered = false

func _on_pressed() -> void:
	pass

extends TextureButton

@onready var isFollowing = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if isFollowing:
		self.position = get_parent().get_local_mouse_position() - (self.size * self.scale) / 2.0

func _on_button_down() -> void:
	isFollowing = false if isFollowing else true

func _on_button_up() -> void:
	pass

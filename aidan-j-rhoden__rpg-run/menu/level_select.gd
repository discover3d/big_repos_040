extends Control
@onready var texture_rect: TextureRect = $ImageMargin/TextureRect
@onready var title: Label = $TitleMargin/title
@export var number: int

var mouse_inside: bool = false

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot") and mouse_inside:
		get_node("/root/Main/Menu").load_level(number)


func set_title(text):
	title.text = text


func set_image(path):
	if path:
		texture_rect.texture = load(path)


func _on_mouse_entered() -> void:
	mouse_inside = true


func _on_mouse_exited() -> void:
	mouse_inside = false

extends CanvasLayer

@onready var PLAYER = preload("res://characters/x_bot/player.tscn")
@onready var LEVEL_SELECT = preload("res://menu/level_select.tscn")
@onready var level_container: HBoxContainer = $LevelsLayer/VBoxContainer/MarginContainer/SmoothScrollContainer/HBoxContainer

var finished: bool = false

func _ready() -> void:
	build_levels()


func _input(_event: InputEvent) -> void:
	if finished:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if Input.is_action_just_pressed("quit"):
			get_tree().quit()
		if Input.is_action_just_pressed("restart"):
			load_level(0)
			$FinshedLayer.hide()


func load_level(which):
	if which > len(Globals.level_data) or typeof(which) != TYPE_INT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		OS.alert("You tried to load a non-existent level!\nPrepare to die!")
		get_tree().quit()

	$UI.hide()
	$LevelsLayer.hide()
	$SettingsLayer.hide()

	$LoadingLayer/AnimationPlayer.play("fade")
	Globals.current_level = which
	for child in get_node("../Level").get_children(): get_node("../Level").remove_child(child)
	var loaded_level = load(Globals.level_data[which][2]).instantiate()
	var character = PLAYER.instantiate()
	get_node("../Level").add_child(loaded_level)
	loaded_level.add_child(character)
	character.global_position = loaded_level.get_node("start_position").global_position


func build_levels():
	#var directory = DirAccess.open("res://levels")
	#if directory:
		#directory.list_dir_begin()
		#var file_name = directory.get_next()
		#while file_name != "":
			#if not directory.current_is_dir() and file_name.right(5) == ".tscn":
				#levels.append("res://levels/" + file_name)
			#file_name = directory.get_next()
	#else:
		#print("An error occurred when trying to access the path.")
		#get_tree().quit(1)

	var index = 0
	for level in Globals.level_data:
		var miniLevel = LEVEL_SELECT.instantiate()
		level_container.add_child(miniLevel)
		miniLevel.set_title(Globals.level_data[index][0])
		miniLevel.set_image(Globals.level_data[index][1])
		miniLevel.number = index
		index += 1


func _on_start_pressed() -> void:
	$UI.hide() # Hide the menu
	Globals.current_level = 0
	load_level(0)


func _on_levels_pressed() -> void:
	$UI.hide()
	$LevelsLayer.show()


func _on_exit_pressed() -> void:
	$LevelsLayer.hide()
	$SettingsLayer.hide()
	$UI.show()


func _on_settings_pressed() -> void:
	$UI.hide()
	$SettingsLayer.show()


func _on_quit_pressed() -> void:
	get_tree().quit()

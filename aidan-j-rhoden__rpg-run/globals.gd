extends Node

@export var character_data: Array = [
	["X Bot", "res://characters/x_bot/player.tscn"],
	["Y Bot", "res://characters/y_bot/y-bot.tscn"]
]

@export var level_data: Array = [
	["Tutorial", "res://levels/icons/tutorial.jpg", "res://levels/level_00.tscn"],
	["Level 1", "res://levels/icons/level_01.jpg", "res://levels/level_01.tscn"],
	["Level 2", "res://levels/icons/level_02.jpg", "res://levels/level_02.tscn"]
]

@export var current_level: int = 0

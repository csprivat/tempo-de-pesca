extends Node

# Preview only: never grants rewards, clears pending flags, or writes a save.
func _ready() -> void:
	var cutscene := preload("res://scenes/PituacuCutscene.tscn").instantiate()
	cutscene.completed.connect(func() -> void: get_tree().quit())
	add_child(cutscene)

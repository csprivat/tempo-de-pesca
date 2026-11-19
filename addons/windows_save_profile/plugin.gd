@tool
extends EditorPlugin

class SaveProfileExport extends EditorExportPlugin:
	func _get_name() -> String:
		return "WindowsSaveProfile"

	func _export_begin(features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void:
		if "windows_distribution" in features:
			var profile_id := Crypto.new().generate_random_bytes(16).hex_encode()
			add_file("res://windows_save_profile.id", profile_id.to_utf8_buffer(), false)

var _profile_export: SaveProfileExport

func _enter_tree() -> void:
	_profile_export = SaveProfileExport.new()
	add_export_plugin(_profile_export)

func _exit_tree() -> void:
	remove_export_plugin(_profile_export)
	_profile_export = null

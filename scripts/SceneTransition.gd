extends CanvasLayer

signal transition_finished(path: String)
signal transition_failed(path: String, error: int)

var busy := false
var _shade: ColorRect
var _loader: Control
var _error_panel: PanelContainer
var _failure: Callable
var _previous_paused := false
var _path := ""
enum Phase { IDLE, COVER, LOAD, SWAP, REVEAL, ERROR }
var _phase := Phase.IDLE
var _elapsed := 0.0
var _worker: Thread

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().scene_changed.connect(_on_scene_changed)
	layer = 1000
	_shade = ColorRect.new()
	_shade.color = UISkin.INK
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	_loader = Control.new()
	_loader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.add_child(_loader)
	_loader.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var float_sprite := AnimatedSprite2D.new()
	float_sprite.sprite_frames = preload("res://assets/shared/ui/animations/ui_float_idle_v1.tres")
	float_sprite.scale = Vector2.ONE * 0.4
	float_sprite.play(&"idle")
	_loader.add_child(float_sprite)
	var label := Label.new()
	label.theme = UISkin.THEME
	label.text = tr("ui_loading")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loader.add_child(label)
	UISkin.place(label, Rect2(-200, 70, 400, 50))
	_loader.hide()
	_error_panel = PanelContainer.new()
	_error_panel.theme = UISkin.menu_theme()
	_shade.add_child(_error_panel)
	_error_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_error_panel.offset_left = -340
	_error_panel.offset_right = 340
	_error_panel.offset_top = -130
	_error_panel.offset_bottom = 130
	var body := VBoxContainer.new()
	_error_panel.add_child(body)
	var message := Label.new()
	message.text = tr("ui_load_failed")
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(message)
	var back := Button.new()
	back.text = tr("back")
	UISkin.menu_icon(back, UISkin.MENU_BACK_ICON)
	back.pressed.connect(_dismiss_error)
	body.add_child(back)
	_error_panel.hide()
	hide()

func change_to(path: String, on_failure: Callable = Callable()) -> Error:
	if busy:
		return ERR_BUSY
	if not ResourceLoader.exists(path, "PackedScene"):
		return ERR_FILE_NOT_FOUND
	_worker = Thread.new()
	var request := _worker.start(_load_scene.bind(path))
	if request != OK:
		_worker = null
		return request
	busy = true
	_path = path
	_failure = on_failure
	_previous_paused = get_tree().paused
	get_tree().paused = true
	_shade.modulate.a = 0.0
	_loader.hide()
	_error_panel.hide()
	show()
	_elapsed = 0.0
	_phase = Phase.COVER
	return OK

func _process(delta: float) -> void:
	_elapsed += delta
	match _phase:
		Phase.COVER:
			_shade.modulate.a = minf(1.0, _elapsed / 0.18)
			if _elapsed >= 0.18:
				_phase = Phase.LOAD
				_elapsed = 0.0
		Phase.LOAD:
			_poll_resource()
		Phase.REVEAL:
			_shade.modulate.a = maxf(0.0, 1.0 - _elapsed / 0.18)
			if _elapsed >= 0.18:
				var completed_path := _path
				_phase = Phase.IDLE
				busy = false
				_failure = Callable()
				hide()
				transition_finished.emit(completed_path)

func _poll_resource() -> void:
	if _worker.is_alive():
		_update_loading_view(ResourceLoader.THREAD_LOAD_IN_PROGRESS, int(_elapsed * 1000))
		return
	var packed := _worker.wait_to_finish() as PackedScene
	_worker = null
	_update_loading_view(ResourceLoader.THREAD_LOAD_LOADED, 0)
	if packed == null:
		_fail(ERR_INVALID_DATA)
		return
	_loader.hide()
	get_tree().paused = false
	_phase = Phase.SWAP
	var error := get_tree().change_scene_to_packed(packed)
	if error != OK:
		_fail(error)
		return

func _load_scene(path: String) -> Resource:
	# Load resources on the worker; instantiate nodes only on the main thread.
	# This avoids the threaded-request leak reproduced by ResourceLifecycleProbe.
	return ResourceLoader.load(path, "PackedScene")

func _exit_tree() -> void:
	if _worker != null and _worker.is_started():
		_worker.wait_to_finish()
	_worker = null

func _on_scene_changed() -> void:
	if _phase == Phase.SWAP:
		# A narrative destination may pause itself. Preserve its decision.
		_elapsed = 0.0
		_phase = Phase.REVEAL

func _fail(error: Error) -> void:
	_phase = Phase.ERROR
	get_tree().paused = true
	_loader.hide()
	_error_panel.show()
	(_error_panel.get_child(0).get_child(0) as Label).text = tr("ui_load_failed")
	var back := _error_panel.get_child(0).get_child(1) as Button
	back.text = tr("back")
	back.grab_focus()
	transition_failed.emit(_path, error)

func _update_loading_view(status: int, elapsed_msec: int) -> void:
	_loader.visible = status == ResourceLoader.THREAD_LOAD_IN_PROGRESS and elapsed_msec >= 350
	if _loader.visible:
		(_loader.get_child(1) as Label).text = tr("ui_loading")

func _dismiss_error() -> void:
	_phase = Phase.IDLE
	get_tree().paused = _previous_paused
	var callback := _failure
	_failure = Callable()
	busy = false
	hide()
	if callback.is_valid():
		callback.call()

func _input(_event: InputEvent) -> void:
	if busy and not _error_panel.visible:
		get_viewport().set_input_as_handled()

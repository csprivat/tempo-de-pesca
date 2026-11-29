extends CanvasLayer

signal completed

const SIZE := Vector2(1920, 1080)
const SPEED := 42.0
const MUSIC: AudioStream = preload("res://assets/audio/music/growing_up_scott_buckley.mp3")
const FONT: Font = preload("res://assets/shared/ui/fonts/nunito_sans_variable.ttf")
const TEXT := """TEMPO DE PESCA
Uma jornada sobre memórias


CONCEPÇÃO E CRIAÇÃO
DIREÇÃO GERAL E CRIATIVA
GAME DESIGN E MECÂNICAS
PERSONAGENS, CENÁRIOS E ANIMAÇÃO
PROGRAMAÇÃO E DESENVOLVIMENTO
DIREÇÃO DE ÁUDIO E SOUND DESIGN
PESQUISA, PRODUÇÃO E TESTES

Cristian S. Privat


FERRAMENTAS DE CRIAÇÃO
Godot Engine · Codex
AutoSprite · geração de imagens OpenAI
FFmpeg


AGRADECIMENTO ESPECIAL
Ricardo Andrade

Por fornecer acesso ao GPT Plus,
ferramenta que tornou possível o
desenvolvimento deste jogo.


MÚSICAS
Growing Up e Childhood
Scott Buckley · CC BY 4.0
www.scottbuckley.com.au
creativecommons.org/licenses/by/4.0/

ÁUDIOS DE TERCEIROS
Nature Sounds Pack — Antoinemax
CC BY 4.0 · OpenGameArt.org
Áudio adaptado para volume, formato e repetição.

Lake Ambience — Alexander / Orange Free Sounds
CC BY-NC 4.0 · orangefreesounds.com
Adaptado para repetição.
creativecommons.org/licenses/by-nc/4.0/

Menu Selection Click — NenadSimic
CC BY 3.0 · OpenGameArt.org
creativecommons.org/licenses/by/3.0/

OUTROS SONS
Memoraphile / You're Perfect Studio
Fantozzi e qubodup · EZduzziteh
RandomMind · jordir · SamsterBirdies
artisticdude · BranndyBottle
danielpodlovics · fvcalderan · Listener


Feito com carinho para Arthur.

Obrigado por jogar.
"""

var canvas: Control
var scroll_text: RichTextLabel
var clip: Control
var movie: VideoStreamPlayer
var elapsed := 0.0
var done := false
var was_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 95
	was_paused = get_tree().paused
	get_tree().paused = true
	_build()
	get_viewport().size_changed.connect(_fit)
	_fit()
	AudioManager.play_music(MUSIC, "Music", -12.0, 2.0)

func _build() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color("172b2b")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	canvas = Control.new()
	canvas.size = SIZE
	canvas.theme = UISkin.THEME
	add_child(canvas)
	# Slightly tilted prints recall an album while keeping each image visible.
	var layouts := [
		["photo1.jpg", 695, 75, 370, 310, -3],
		["photo2.jpg", 1080, 75, 370, 310, 3],
		["photo4.jpg", 695, 385, 370, 310, 3],
		["photo6.jpg", 1080, 385, 370, 310, -3],
		["photo7.jpg", 1065, 700, 370, 310, -2],
		["arthur-memoria.jpg", 700, 760, 230, 260, -3, 1.15],
	]
	for item: Array in layouts:
		_add_photo(item)
	_add_video()
	_add_photo(["arthur-pesca.jpg", 1610, 760, 230, 260, 3])
	var wash := ColorRect.new()
	wash.color = Color(0.09, 0.16, 0.14, 0.24)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(wash)
	UISkin.place(wash, Rect2(Vector2.ZERO, SIZE))
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.10, 0.10, 0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(shade)
	UISkin.place(shade, Rect2(0, 0, 660, 1080))
	clip = Control.new()
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(clip)
	UISkin.place(clip, Rect2(45, 30, 570, 905))
	scroll_text = RichTextLabel.new()
	scroll_text.bbcode_enabled = true
	var formatted := "[center]"
	for line: String in TEXT.split("\n"):
		if not line.is_empty() and line == line.to_upper():
			formatted += "[b]" + line + "[/b]\n"
		else:
			formatted += line + "\n"
	scroll_text.text = formatted + "[/center]"
	scroll_text.fit_content = true
	scroll_text.scroll_active = false
	scroll_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll_text.add_theme_font_override("normal_font", FONT)
	var bold_font := FontVariation.new()
	bold_font.base_font = FONT
	bold_font.variation_opentype = {"wght": 800.0}
	scroll_text.add_theme_font_override("bold_font", bold_font)
	scroll_text.add_theme_font_size_override("normal_font_size", 29)
	scroll_text.add_theme_font_size_override("bold_font_size", 29)
	scroll_text.add_theme_color_override("default_color", Color("f7ecd7"))
	scroll_text.add_theme_constant_override("line_separation", 9)
	clip.add_child(scroll_text)
	scroll_text.position = Vector2(0, clip.size.y)
	scroll_text.size = Vector2(570, 1)
	var skip := Button.new()
	skip.theme = UISkin.menu_theme()
	UISkin.menu_icon(skip, UISkin.MENU_NEXT_ICON, 17)
	skip.text = "Pular créditos"
	skip.add_theme_font_size_override("font_size", 17)
	canvas.add_child(skip)
	UISkin.place(skip, Rect2(239, 1007, 182, 33.6))
	skip.pressed.connect(finish)
	skip.grab_focus()

func _add_photo(item: Array) -> void:
	var texture: Texture2D = load("res://assets/shared/credits/" + item[0])
	var available := Vector2(float(item[3]) - 32.0, float(item[4]) - 32.0)
	var image_size := texture.get_size()
	var factor := minf(available.x / image_size.x, available.y / image_size.y)
	var fitted_size := image_size * factor
	var frame_size := fitted_size + Vector2(32, 32)
	var frame := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f1e6cf")
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 16
	frame.add_theme_stylebox_override("panel", style)
	frame.size = frame_size
	frame.position = Vector2(item[1], item[2]) + (Vector2(item[3], item[4]) - frame_size) * 0.5
	frame.pivot_offset = frame.size * 0.5
	var extra_scale := float(item[6]) if item.size() > 6 else 1.0
	frame.scale = Vector2.ONE * 1.38 * extra_scale
	frame.rotation_degrees = item[5]
	canvas.add_child(frame)
	var photo := TextureRect.new()
	photo.texture = texture
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo.modulate = Color(1.0, 0.97, 0.90)
	frame.add_child(photo)
	UISkin.place(photo, Rect2(Vector2(16, 16), fitted_size))

func _add_video() -> void:
	var frame := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f1e6cf")
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 16
	frame.add_theme_stylebox_override("panel", style)
	frame.position = Vector2(1495, 190)
	frame.size = Vector2(390, 700)
	frame.pivot_offset = frame.size * 0.5
	frame.rotation_degrees = 2
	canvas.add_child(frame)
	movie = VideoStreamPlayer.new()
	movie.stream = load("res://assets/shared/credits/memoria.ogv")
	movie.expand = true
	movie.volume = 0.0
	frame.add_child(movie)
	UISkin.place(movie, Rect2(21, 14, 348, 624))
	movie.finished.connect(func() -> void: if not done: movie.play())
	movie.play()

func _fit() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var factor := minf(viewport_size.x / SIZE.x, viewport_size.y / SIZE.y)
	canvas.scale = Vector2.ONE * factor
	canvas.position = (viewport_size - SIZE * factor) * 0.5

func _process(delta: float) -> void:
	if done:
		return
	elapsed += delta
	scroll_text.position.y -= SPEED * delta
	if scroll_text.position.y + scroll_text.size.y < -40:
		finish()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		finish()

func finish() -> void:
	if done:
		return
	done = true
	movie.stop()
	AudioManager.stop_music("Music", 0.6)
	get_tree().paused = was_paused
	var standalone := get_tree().current_scene == self
	completed.emit()
	if standalone:
		# F6 runs this scene without the Pituaçu parent that normally handles completion.
		if SceneTransition.change_to("res://scenes/Main.tscn") != OK:
			get_tree().call_deferred("change_scene_to_file", "res://scenes/Main.tscn")
	else:
		queue_free()

func _exit_tree() -> void:
	if not done:
		AudioManager.stop_music("Music", 0.0)
		get_tree().paused = was_paused

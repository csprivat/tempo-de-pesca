extends Node2D

# Small distant silhouettes, drawn and articulated natively; no fish interaction.
var elapsed := 0.0
var next_pass := 4.0
var flock: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var pass_count := 0
const MAP_LEFT := 40.0
const MAP_RIGHT := 3800.0
const OFFSCREEN_MARGIN := 192.0

func _ready() -> void:
	rng.seed = 7319

func _process(delta: float) -> void:
	elapsed += delta
	next_pass -= delta
	if next_pass <= 0.0 and flock.is_empty():
		start_pass()
	var view_bounds := _view_horizontal_bounds()
	for i in range(flock.size() - 1, -1, -1):
		var bird := flock[i]
		bird["x"] = float(bird.x) + float(bird.speed) * delta
		# Only retire at the destination side, beyond both map and visible area.
		# A newly spawned bird must survive outside the entry edge as it approaches.
		var destination := float(bird.exit_x)
		var exited := float(bird.x) > maxf(destination, view_bounds.y + OFFSCREEN_MARGIN) if float(bird.speed) > 0.0 else float(bird.x) < minf(destination, view_bounds.x - OFFSCREEN_MARGIN)
		if exited:
			flock.remove_at(i)
	queue_redraw()

func start_pass() -> void:
	pass_count += 1
	var direction := 1.0 if pass_count % 2 == 1 else -1.0
	var count := 3 if pass_count % 2 == 1 else 1
	var height := rng.randf_range(235.0, 390.0)
	var view_bounds := _view_horizontal_bounds()
	var left := minf(to_local(Vector2(MAP_LEFT, 0)).x, view_bounds.x) - OFFSCREEN_MARGIN
	var right := maxf(to_local(Vector2(MAP_RIGHT, 0)).x, view_bounds.y) + OFFSCREEN_MARGIN
	var start_x := left if direction > 0.0 else right
	for i in range(count):
		# Followers begin further outside the map, never ahead of the first bird.
		flock.append({"x": start_x - i * 44.0 * direction,
			"y": height + rng.randf_range(-25.0, 25.0),
			"speed": direction * rng.randf_range(57.0, 60.0),
			"size": rng.randf_range(7.0, 11.5), "phase": rng.randf_range(0.0, TAU),
			"exit_x": right if direction > 0.0 else left})
	next_pass = rng.randf_range(62.0, 88.0)

func _view_horizontal_bounds() -> Vector2:
	# Transform the viewport into this node's coordinate space, including zoom.
	# The camera is consulted only for safe spawning/retirement, never to move birds.
	var view := get_viewport().get_visible_rect()
	var inverse := get_global_transform_with_canvas().affine_inverse()
	var left := (inverse * view.position).x
	var right := (inverse * view.end).x
	return Vector2(minf(left, right), maxf(left, right))

func _draw() -> void:
	for bird in flock:
		var phase := elapsed * 5.4 + float(bird.phase)
		var gliding := sin(elapsed * 0.5 + float(bird.phase)) > 0.45
		var lift := -0.22 if gliding else sin(phase) * 1.15
		var span := float(bird.size)
		var origin := Vector2(float(bird.x), float(bird.y) + sin(elapsed * 0.8 + float(bird.phase)) * 4.0)
		var ink := Color(0.23, 0.29, 0.30, 0.86)
		# Side profile: horizontal body, forward head/beak and trailing tail.
		# Mirror the ENTIRE anatomy with travel direction, including both wings.
		var facing := 1.0 if float(bird.speed) > 0.0 else -1.0
		draw_set_transform(origin, 0.0, Vector2(facing * span, span))
		_draw_wing(lift * 0.8, Vector2(-0.10, -0.07), Color(0.30, 0.36, 0.37, 0.84))
		var body := PackedVector2Array()
		for i in range(20):
			var angle := TAU * i / 20.0
			body.append(Vector2(cos(angle) * 0.50, sin(angle) * 0.17))
		draw_colored_polygon(body, ink)
		draw_colored_polygon(PackedVector2Array([Vector2(-0.38, 0.02), Vector2(-0.95, -0.13), Vector2(-0.84, 0.14)]), ink)
		draw_circle(Vector2(0.43, -0.12), 0.19, ink)
		draw_colored_polygon(PackedVector2Array([Vector2(0.55, -0.16), Vector2(0.89, -0.08), Vector2(0.56, -0.02)]), ink)
		_draw_wing(lift, Vector2.ZERO, ink)
	draw_set_transform(Vector2.ZERO)

func _draw_wing(lift: float, offset: Vector2, ink: Color) -> void:
	# The visible wing beats above/below the shoulder and sweeps backward;
	# it never opens into the symmetrical frontal silhouette used previously.
	# Both edges progress monotonically along x, so the mesh cannot intersect
	# itself when the wing passes through the horizontal phase of the beat.
	var wing := PackedVector2Array([Vector2(0.10, -0.11), Vector2(-0.25, lift * 0.4 - 0.11),
		Vector2(-0.76, lift - 0.01), Vector2(-0.76, lift + 0.01),
		Vector2(-0.25, lift * 0.4 + 0.11), Vector2(0.10, 0.11)])
	for i in range(wing.size()):
		wing[i] += offset
	draw_colored_polygon(wing, ink)

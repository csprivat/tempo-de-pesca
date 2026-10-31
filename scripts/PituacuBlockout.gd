extends Node2D

## Layout only: deliberately uses flat shapes until the approved art phase.
func _draw() -> void:
	# Open sky and distant park skyline give Pituaçu a broader, daytime lagoon
	# silhouette than the enclosed coastal composition used by ACT II.
	draw_rect(Rect2(0, 0, 3840, 1600), Color("8bc7d6"))
	draw_circle(Vector2(3360, 185), 92.0, Color("f4dd91"))
	for building: Rect2 in [
		Rect2(2960, 265, 105, 170), Rect2(3080, 220, 135, 215),
		Rect2(3235, 285, 95, 150), Rect2(3350, 245, 125, 190)
	]:
		draw_rect(building, Color("759399"))
		draw_rect(Rect2(building.position + Vector2(15, 22), Vector2(building.size.x - 30, 8)), Color(0.75, 0.88, 0.88, 0.55))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 390), Vector2(420, 330), Vector2(850, 380),
		Vector2(1260, 300), Vector2(1730, 395), Vector2(2200, 315),
		Vector2(2670, 390), Vector2(3140, 335), Vector2(3840, 385),
		Vector2(3840, 505), Vector2(0, 505)
	]), Color("315d48"))
	for center: Vector2 in [
		Vector2(180, 350), Vector2(610, 330), Vector2(1050, 345),
		Vector2(1510, 330), Vector2(1990, 350), Vector2(2470, 335),
		Vector2(2850, 360), Vector2(3620, 340)
	]:
		draw_circle(center, 120.0, Color("3d6b4e"))

	# Wide lagoon with sparse reflections instead of the repeated horizontal
	# bands that made the first blockout read like Itacimirim.
	draw_rect(Rect2(0, 470, 3840, 610), Color("4d8b8b"))
	for reflection in [
		[Vector2(120, 575), Vector2(760, 560)],
		[Vector2(1010, 650), Vector2(1710, 630)],
		[Vector2(2050, 545), Vector2(2700, 570)],
		[Vector2(2920, 700), Vector2(3660, 675)],
		[Vector2(520, 790), Vector2(1260, 770)],
		[Vector2(2390, 835), Vector2(3180, 815)]
	]:
		draw_line(reflection[0], reflection[1], Color(0.75, 0.91, 0.87, 0.23), 5.0, true)
	_draw_pedal_boat(Vector2(2670, 625), 0.72)
	_draw_pedal_boat(Vector2(3190, 570), 0.48)

	# Curved grassy peninsula and park path. Gameplay remains side-on, but the
	# shoreline no longer shares ACT II's exact straight corridor silhouette.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 745), Vector2(430, 775), Vector2(860, 825),
		Vector2(1320, 885), Vector2(1800, 925), Vector2(2260, 940),
		Vector2(2720, 915), Vector2(3200, 855), Vector2(3840, 775),
		Vector2(3840, 1080), Vector2(0, 1080)
	]), Color("55743f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(520, 886), Vector2(1160, 914), Vector2(1740, 932),
		Vector2(2360, 934), Vector2(2940, 910), Vector2(3370, 875),
		Vector2(3450, 972), Vector2(3000, 1008), Vector2(2380, 1028),
		Vector2(1700, 1026), Vector2(1080, 1008), Vector2(470, 970)
	]), Color("c8b681"))
	draw_polyline(PackedVector2Array([
		Vector2(0, 745), Vector2(430, 775), Vector2(860, 825),
		Vector2(1320, 885), Vector2(1800, 925), Vector2(2260, 940),
		Vector2(2720, 915), Vector2(3200, 855), Vector2(3840, 775)
	]), Color("77925b"), 12.0, true)
	draw_rect(Rect2(0, 1040, 3840, 40), Color("304b32"))

	# Cristian's tree and the authored snag anchor at (1435, 650).
	draw_line(Vector2(1170, 900), Vector2(1265, 315), Color("554a31"), 58.0, true)
	draw_line(Vector2(1240, 535), Vector2(1435, 650), Color("554a31"), 20.0, true)
	for center: Vector2 in [
		Vector2(1070, 315), Vector2(1240, 270), Vector2(1430, 330),
		Vector2(1160, 430), Vector2(1480, 440)
	]:
		draw_circle(center, 150.0, Color("2f5a3b"))

	# Park furniture and palms make the walkable bank recognizable even before
	# final assets exist.
	draw_line(Vector2(650, 820), Vector2(820, 820), Color("65523a"), 16.0, true)
	draw_line(Vector2(675, 820), Vector2(665, 900), Color("4b4030"), 9.0, true)
	draw_line(Vector2(795, 820), Vector2(810, 900), Color("4b4030"), 9.0, true)
	for palm_x: float in [3020.0, 3440.0]:
		draw_line(Vector2(palm_x, 840), Vector2(palm_x + 70, 300), Color("736846"), 28.0, true)
		for endpoint: Vector2 in [
			Vector2(palm_x - 120, 345), Vector2(palm_x - 40, 245),
			Vector2(palm_x + 145, 245), Vector2(palm_x + 220, 355)
		]:
			draw_line(Vector2(palm_x + 70, 300), endpoint, Color("376447"), 25.0, true)
	for reed_x in range(260, 3700, 290):
		var shore_y := 885.0 + sin(float(reed_x) * 0.0022) * 25.0
		draw_line(Vector2(reed_x, shore_y + 38), Vector2(reed_x - 8, shore_y), Color("6d874e"), 5.0, true)

func _draw_pedal_boat(origin: Vector2, scale_factor: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		origin + Vector2(-70, 0) * scale_factor,
		origin + Vector2(55, 0) * scale_factor,
		origin + Vector2(35, 24) * scale_factor,
		origin + Vector2(-55, 24) * scale_factor
	]), Color("e3e7da"))
	draw_line(origin + Vector2(15, 0) * scale_factor, origin + Vector2(28, -55) * scale_factor, Color("e3e7da"), 12.0 * scale_factor, true)
	draw_circle(origin + Vector2(32, -61) * scale_factor, 10.0 * scale_factor, Color("e3e7da"))

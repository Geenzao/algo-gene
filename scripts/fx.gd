class_name Fx
extends Node2D
## Petits effets visuels, qui se suppriment tout seuls une fois terminés.

const DUST := preload("res://assets/fellwatch/fx_dust_strip4_16x16.png")
const COLOR_CATCH := Color("fff3b0")
const COLOR_MISS := Color("e0604c")

enum Kind { CATCH, MISS }

const CATCH_DURATION := 0.6
const DUST_FRAMES := 4
const DUST_DURATION := 0.35
const DUST_SIZE := 64.0
const MISS_RADIUS := 22.0

var _kind := Kind.CATCH
var _duration := CATCH_DURATION
var _age := 0.0


## Lièvre attrapé : un nuage de poussière et un « +1 » qui monte.
static func caught(at: Vector2) -> Fx:
	return _create(Kind.CATCH, at, CATCH_DURATION)


## Clic raté : un cercle qui se vide. Quand il a disparu, on peut recliquer.
static func missed(at: Vector2) -> Fx:
	return _create(Kind.MISS, at, Config.MISS_COOLDOWN)


static func _create(kind: Kind, at: Vector2, duration: float) -> Fx:
	var fx := Fx.new()
	fx._kind = kind
	fx._duration = duration
	fx.position = at
	fx.z_index = 2  # au-dessus de la végétation et de la neige
	return fx


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age >= _duration:
		queue_free()


func _draw() -> void:
	var progress := minf(_age / _duration, 1.0)
	match _kind:
		Kind.CATCH:
			var frame := int(_age / DUST_DURATION * DUST_FRAMES)
			if frame < DUST_FRAMES:
				var corner := Vector2(-DUST_SIZE / 2.0, -DUST_SIZE * 0.75)
				draw_texture_rect_region(DUST, Rect2(corner, Vector2(DUST_SIZE, DUST_SIZE)), Rect2(frame * 16, 0, 16, 16))
			var text_position := Vector2(-14, -40 - 30 * progress)
			var fade := Color(1, 1, 1, 1.0 - progress * progress)
			# Contour sombre : lisible sur l'herbe comme sur la neige.
			draw_string_outline(ThemeDB.fallback_font, text_position, "+1", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 8, Color.BLACK * fade)
			draw_string(ThemeDB.fallback_font, text_position, "+1", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, COLOR_CATCH * fade)
		Kind.MISS:
			draw_arc(Vector2.ZERO, MISS_RADIUS, -PI / 2, -PI / 2 + TAU * (1.0 - progress), 32, COLOR_MISS, 5.0)
			draw_line(Vector2(-8, -8), Vector2(8, 8), COLOR_MISS, 4.0)
			draw_line(Vector2(-8, 8), Vector2(8, -8), COLOR_MISS, 4.0)

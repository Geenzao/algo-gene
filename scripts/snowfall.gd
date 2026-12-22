extends Node2D
## Flocons qui tombent sur le pré pendant l'hiver. Purement décoratif.

const FLAKES := preload("res://assets/fellwatch/fx_snowfall_strip8_64x64.png")
const CELL := 64.0
const FRAMES := 8
const FPS := 8.0

var _time := 0.0


func _process(delta: float) -> void:
	var before := int(_time * FPS)
	_time += delta
	if visible and int(_time * FPS) != before:
		queue_redraw()


func _draw() -> void:
	var frame := int(_time * FPS) % FRAMES
	var field := Config.FIELD
	var tile := CELL * Config.TILE_SCALE
	for y in ceili(field.size.y / tile):
		for x in ceili(field.size.x / tile):
			var corner := field.position + Vector2(x, y) * tile
			# On coupe les tuiles qui dépasseraient du pré.
			var shown := (field.end - corner).min(Vector2(tile, tile))
			draw_texture_rect_region(FLAKES, Rect2(corner, shown),
				Rect2(Vector2(frame * CELL, 0), shown / Config.TILE_SCALE))

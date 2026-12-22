extends Node2D
## Scène principale : dessine le pré et y place la population de lièvres.
## R : recommencer avec une nouvelle population au hasard.

const HareScene := preload("res://scenes/hare.tscn")
const TURF := preload("res://assets/fellwatch/tiles_turf.png")

# Couleurs tirées de la palette Fellwatch.
const COLOR_OUTSIDE := Color("223d30")
const COLOR_FENCE := Color("85573a")

## Distance minimale entre un lièvre et le bord du pré.
const SPAWN_MARGIN := 64.0

## Les individus de la génération en cours.
var population: Array[Genome] = []

@onready var hares: Node2D = $Hares


func _ready() -> void:
	for i in Config.POPULATION_SIZE:
		population.append(Genome.random())
	_spawn_hares()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_R:
		get_tree().reload_current_scene()


## Crée un lièvre par génome, à une position au hasard dans le pré.
func _spawn_hares() -> void:
	var area := Config.FIELD.grow(-SPAWN_MARGIN)
	for genome in population:
		var hare: Hare = HareScene.instantiate()
		hare.genome = genome
		hare.position = Vector2(
			randf_range(area.position.x, area.end.x),
			randf_range(area.position.y, area.end.y))
		hares.add_child(hare)


## Le pré : de l'herbe pleine, avec quelques variantes (pâquerettes, trèfle...).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), COLOR_OUTSIDE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7  # toujours le même pré
	var tile := 16.0 * Config.TILE_SCALE
	var field := Config.FIELD
	for y in int(field.size.y / tile):
		for x in int(field.size.x / tile):
			var col := 1  # tuile d'herbe pleine (ligne 5, colonne 1)
			if rng.randf() < 0.17:
				col = rng.randi_range(2, 8)  # une des 7 variantes
			var dest := Rect2(field.position + Vector2(x, y) * tile, Vector2(tile, tile))
			draw_texture_rect_region(TURF, dest, Rect2(col * 16, 5 * 16, 16, 16))
	draw_rect(field, COLOR_FENCE, false, 6.0)

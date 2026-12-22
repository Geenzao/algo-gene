class_name Vegetation
extends Node2D
## Arbres, rochers et plantes du pré. Ils cachent en partie les lièvres qui
## passent derrière, mais n'empêchent ni de courir ni de cliquer.
## L'origine de chaque élément est à sa base, comme pour les lièvres (tri en Y).

const HEATH := [preload("res://assets/fellwatch/tiles_heath.png"), preload("res://assets/fellwatch/tiles_heath_snow.png")]
const TREE := [preload("res://assets/fellwatch/prop_rowan_48x64.png"), preload("res://assets/fellwatch/prop_rowan_snow_48x64.png")]
const BOULDER := [preload("res://assets/fellwatch/prop_boulder_large_32x32.png"), preload("res://assets/fellwatch/prop_boulder_large_snow_32x32.png")]

## Colonnes de tiles_heath : bruyère (0 à 2), fougère (3, 4), hautes herbes (6), fleurs (7).
## Une colonne répétée sort plus souvent.
const PLANT_COLUMNS: Array[int] = [0, 1, 2, 3, 4, 4, 6, 6, 6, 6, 7]

const PROP_SCALE := 2.0
const PLANT_SCALE := 3.0
## Écart minimal avec les éléments déjà placés (px).
const TREE_SPACING := 210.0
const BOULDER_SPACING := 150.0
const PLANT_SPACING := 52.0
## Le feuillage monte haut : un arbre doit être assez bas pour rester dans le pré.
const TREE_TOP_MARGIN := 140.0

## Zones, par rapport à la base, où un lièvre serait entièrement invisible.
const TREE_HIDDEN := Rect2(-34, -104, 68, 64)
const BOULDER_HIDDEN := Rect2(-26, -28, 52, 28)

var _hidden_zones: Array[Rect2] = []
## Bases de tous les éléments déjà placés.
var _taken: Array[Vector2] = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11  # toujours la même disposition
	var area := Config.FIELD.grow(-40.0)
	var tree_area := area.grow_side(SIDE_TOP, -TREE_TOP_MARGIN)

	for base in _scatter(rng, Config.TREE_COUNT, tree_area, TREE_SPACING):
		_add(TREE, Rect2(0, 0, 48, 64), Vector2(24, 61), PROP_SCALE, base)
		_hidden_zones.append(Rect2(base + TREE_HIDDEN.position, TREE_HIDDEN.size))
	for base in _scatter(rng, Config.BOULDER_COUNT, area, BOULDER_SPACING):
		_add(BOULDER, Rect2(0, 0, 32, 32), Vector2(16, 29), PROP_SCALE, base)
		_hidden_zones.append(Rect2(base + BOULDER_HIDDEN.position, BOULDER_HIDDEN.size))
	for base in _scatter(rng, Config.PLANT_COUNT, area, PLANT_SPACING):
		var column := PLANT_COLUMNS[rng.randi() % PLANT_COLUMNS.size()]
		_add(HEATH, Rect2(column * 16, 0, 16, 16), Vector2(8, 14), PLANT_SCALE, base)


## Change toutes les images entre la version normale et la version enneigée.
func set_snowing(snowing: bool) -> void:
	for sprite: Sprite2D in get_children():
		sprite.texture = sprite.get_meta("textures")[1 if snowing else 0]


## Vrai si un lièvre arrêté ici serait entièrement caché. Les lièvres évitent ces
## endroits : sinon ils survivraient par chance et non grâce à leurs gènes.
func hides(point: Vector2) -> bool:
	return _hidden_zones.any(func(zone: Rect2) -> bool: return zone.has_point(point))


## Tire `count` positions au hasard, à au moins `spacing` de tout ce qui est déjà placé.
func _scatter(rng: RandomNumberGenerator, count: int, area: Rect2, spacing: float) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for attempt in count * 30:  # borné : s'il n'y a plus de place, on en met moins
		if points.size() == count:
			break
		var point := Vector2(
			rng.randf_range(area.position.x, area.end.x),
			rng.randf_range(area.position.y, area.end.y))
		if _taken.all(func(other: Vector2) -> bool: return other.distance_to(point) >= spacing):
			points.append(point)
			_taken.append(point)
	return points


## `textures` : [normale, enneigée]. `foot` : le pied de l'élément dans sa cellule.
func _add(textures: Array, cell: Rect2, foot: Vector2, zoom: float, base: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.set_meta("textures", textures)
	sprite.texture = textures[0]
	sprite.region_enabled = true
	sprite.region_rect = cell
	sprite.centered = false
	sprite.offset = -foot
	sprite.scale = Vector2.ONE * zoom
	sprite.position = base
	add_child(sprite)

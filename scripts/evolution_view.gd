class_name EvolutionView
extends Control
## Écran entre deux générations : montre les trois étapes de l'algorithme
## génétique sur de vrais individus, et l'évolution mesurée depuis le début.

const HareScene := preload("res://scenes/hare.tscn")

const GENE_LETTERS := "RVBTI"
const CHILDREN_SHOWN := 6
const COLUMN_WIDTH := 116.0
const LEFT := 32.0
const CHART_LEFT := 790.0
const CHART_SIZE := Vector2(310, 150)
const BAR_HEIGHT := 40.0
const BAR_STEP := 18.0

const COLOR_BACK := Color("141f1a", 0.96)
const COLOR_TEXT := Color("f2ead0")
const COLOR_DIM := Color("9aa892")
const COLOR_SLOT := Color("2b3b32")
## Fond des courbes pour les générations dans la neige.
const COLOR_SNOW := Color("566878")
## Gène non muté, à l'étape 3 : discret pour faire ressortir les mutations.
const COLOR_UNCHANGED := Color("6b7a70")
## Couleur d'un gène selon le parent dont il vient, ou s'il a muté.
const COLOR_PARENTS: Array[Color] = [Color("6fa8dc"), Color("e8a04c")]
const COLOR_MUTATED := Color("ff6fae")

var _title := ""
var _prompt := ""
var _parents: Array[Genome] = []
var _children: Array[Genome] = []
var _history: History


func open(title: String, prompt: String, parents: Array[Genome], children: Array[Genome], history: History) -> void:
	_title = title
	_prompt = prompt
	_parents = parents
	_children = children.slice(0, CHILDREN_SHOWN)
	# Rangés par numéro de parents, pour se lire dans le même ordre que la sélection.
	_children.sort_custom(func(a: Genome, b: Genome) -> bool: return _parent_numbers(a) < _parent_numbers(b))
	_history = history
	_place_hares()
	show()
	queue_redraw()


func _place_hares() -> void:
	for portrait in get_children():
		portrait.queue_free()
	for i in _parents.size():
		_add_portrait(_parents[i], Vector2(_column(i), 154), 1.0)
	for i in _children.size():
		var numbers := _parent_numbers(_children[i])
		_add_portrait(_parents[numbers[0] - 1], Vector2(_column(i) - 24, 258), 0.6)
		_add_portrait(_parents[numbers[1] - 1], Vector2(_column(i) + 24, 258), 0.6)
		_add_portrait(_children[i], Vector2(_column(i), 454), 1.0)


## Numéros (à partir de 1) des deux parents d'un enfant, le plus petit d'abord.
func _parent_numbers(child: Genome) -> Array[int]:
	var numbers: Array[int] = [_parents.find(child.parents[0]) + 1, _parents.find(child.parents[1]) + 1]
	numbers.sort()
	return numbers


func _add_portrait(genome: Genome, feet: Vector2, zoom: float) -> void:
	var hare: Hare = HareScene.instantiate()
	hare.genome = genome
	hare.position = feet
	hare.scale = Vector2.ONE * zoom
	add_child(hare)
	hare.pose()


## Milieu de la colonne i.
func _column(i: int) -> float:
	return LEFT + COLUMN_WIDTH * (i + 0.5)


func _draw() -> void:
	if _history == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), COLOR_BACK)
	_text(Vector2(LEFT, 42), _title, 26)

	_text(Vector2(LEFT, 84), "1. Sélection : les %d meilleurs temps de survie" % _parents.size(), 20)
	for i in _parents.size():
		_text_centered(Vector2(_column(i), 176), "n°%d : %.1f s" % [i + 1, _parents[i].survival_time], 16)

	_text(Vector2(LEFT, 214), "2. Croisement : chaque gène vient d'un des deux parents (%d enfants sur %d)" % [_children.size(), Config.POPULATION_SIZE], 20)
	_text(Vector2(LEFT, 382), "3. Mutation : quelques gènes changent, l'enfant est prêt", 20)
	for i in _children.size():
		var numbers := _parent_numbers(_children[i])
		_text_centered(Vector2(_column(i), 254), "+", 20)
		for side in 2:
			_text_centered(Vector2(_column(i) - 24 + 48 * side, 278), "n°%d" % numbers[side], 16, COLOR_PARENTS[side])
		_draw_genes_crossed(_children[i], Vector2(_column(i) - BAR_STEP * 2.5, 286))
		_draw_genes_final(_children[i], Vector2(_column(i) - BAR_STEP * 2.5, 464))

	_draw_legend(Vector2(LEFT, 552))
	_text(Vector2(CHART_LEFT, 588), _prompt, 20)

	_draw_chart(Vector2(CHART_LEFT, 110), "Temps de survie moyen (s)", _history.survival, Config.ROUND_DURATION, "%.1f")
	_draw_chart(Vector2(CHART_LEFT, 360), "Écart de couleur avec le sol", _history.color_gap, 1.0, "%.2f")


## Les gènes juste après le croisement : la couleur dit de quel parent ils viennent.
func _draw_genes_crossed(child: Genome, corner: Vector2) -> void:
	var left_parent := _parents[_parent_numbers(child)[0] - 1]
	for i in child.genes.size():
		var giver := child.parents[child.origins[i]]
		_draw_gene(corner, i, giver.genes[i], COLOR_PARENTS[0 if giver == left_parent else 1])


## Les gènes définitifs de l'enfant : seuls ceux qui ont muté sont en couleur.
func _draw_genes_final(child: Genome, corner: Vector2) -> void:
	for i in child.genes.size():
		_draw_gene(corner, i, child.genes[i], COLOR_MUTATED if child.mutated[i] else COLOR_UNCHANGED)


## Une barre dont la hauteur est la valeur du gène, avec sa lettre en dessous.
func _draw_gene(corner: Vector2, index: int, value: float, color: Color) -> void:
	var x := corner.x + index * BAR_STEP
	var height := maxf(BAR_HEIGHT * value, 2.0)
	draw_rect(Rect2(x + 2, corner.y, BAR_STEP - 4, BAR_HEIGHT), COLOR_SLOT)
	draw_rect(Rect2(x + 2, corner.y + BAR_HEIGHT - height, BAR_STEP - 4, height), color)
	_text_centered(Vector2(x + BAR_STEP / 2.0, corner.y + BAR_HEIGHT + 17), GENE_LETTERS[index], 16, color)


func _draw_legend(corner: Vector2) -> void:
	var entries := {
		"gène du parent de gauche": COLOR_PARENTS[0],
		"gène du parent de droite": COLOR_PARENTS[1],
		"gène muté": COLOR_MUTATED,
	}
	var x := corner.x
	for label: String in entries:
		draw_rect(Rect2(x, corner.y - 12, 14, 14), entries[label])
		_text(Vector2(x + 22, corner.y), label, 16)
		x += 250.0
	_text(corner + Vector2(0, 28), "R, V, B : couleur     T : taille     I : immobilité", 16, COLOR_DIM)


## Une courbe avec un point par génération. L'axe vertical va de 0 à `top`.
func _draw_chart(corner: Vector2, title: String, values: Array[float], top: float, format: String) -> void:
	_text(corner - Vector2(0, 20), title, 20)
	var bottom := corner.y + CHART_SIZE.y
	draw_rect(Rect2(corner, CHART_SIZE), COLOR_SLOT)
	_text(Vector2(corner.x - 34, corner.y + 12), "%d" % top, 16, COLOR_DIM)
	_text(Vector2(corner.x - 34, bottom), "0", 16, COLOR_DIM)

	# Au moins 10 générations de large, pour que la courbe avance de gauche à droite.
	var step := CHART_SIZE.x / maxf(values.size(), 10)
	for i in values.size():
		if _history.snow[i]:
			draw_rect(Rect2(corner.x + step * i, corner.y, step, CHART_SIZE.y), COLOR_SNOW)
	var points := PackedVector2Array()
	for i in values.size():
		var height := CHART_SIZE.y * minf(values[i] / top, 1.0)
		points.append(Vector2(corner.x + step * (i + 0.5), bottom - height))
	if points.size() > 1:
		draw_polyline(points, COLOR_TEXT, 2.0, true)
	for point in points:
		draw_circle(point, 3.0, COLOR_TEXT)

	_text_centered(Vector2(points[0].x, bottom + 20), "1", 16, COLOR_DIM)
	if points.size() > 1:
		_text_centered(Vector2(points[-1].x, bottom + 20), str(points.size()), 16, COLOR_DIM)
	_text_centered(Vector2(corner.x + CHART_SIZE.x / 2.0, bottom + 38), "génération", 16, COLOR_DIM)
	# Valeur actuelle, à droite du titre.
	_text(Vector2(corner.x + CHART_SIZE.x - 36, corner.y - 20), format % values[-1], 20)


func _text(baseline: Vector2, text: String, font_size: int, color := COLOR_TEXT) -> void:
	draw_string(get_theme_default_font(), baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _text_centered(baseline: Vector2, text: String, font_size: int, color := COLOR_TEXT) -> void:
	var width := get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_text(baseline - Vector2(width / 2.0, 0), text, font_size, color)

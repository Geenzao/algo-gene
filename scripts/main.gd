extends Node2D
## Scène principale : dessine le pré, y place la population de lièvres et gère la chasse.
## Clic gauche : attraper. Entrée : génération suivante (si le quota est atteint). R : tout recommencer au hasard.

const HareScene := preload("res://scenes/hare.tscn")
const TURF := preload("res://assets/fellwatch/tiles_turf.png")

# Couleurs tirées de la palette Fellwatch.
const COLOR_OUTSIDE := Color("223d30")
const COLOR_FENCE := Color("85573a")

## Meilleur score depuis le lancement du jeu (static : gardé quand on recommence).
static var best_score := 0

## Les individus de la génération en cours.
var population: Array[Genome] = []
var generation := 1
var time_left := Config.ROUND_DURATION
var caught := 0
## Total des lièvres attrapés depuis la première génération.
var score := 0
var round_over := false
var _miss_cooldown := 0.0

@onready var hares: Node2D = $Hares
@onready var hud: Hud = $Hud


func _ready() -> void:
	for i in Config.POPULATION_SIZE:
		population.append(Genome.random())
	_start_round()


func _process(delta: float) -> void:
	if round_over:
		return
	time_left = maxf(time_left - delta, 0.0)
	_miss_cooldown = maxf(_miss_cooldown - delta, 0.0)
	hud.update_status(time_left, caught, quota(), _miss_cooldown > 0.0)
	hud.update_progress(generation, score)
	if time_left == 0.0 or caught == population.size():
		_end_round()


func _unhandled_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_try_catch(make_input_local(click).position)
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_ENTER, KEY_KP_ENTER:
			if round_over and quota_reached():
				_next_generation()
			elif round_over:
				get_tree().reload_current_scene()
		KEY_R:
			get_tree().reload_current_scene()


## Nombre de lièvres à attraper dans la génération en cours.
func quota() -> int:
	@warning_ignore("integer_division")  # l'arrondi vers le bas est voulu
	return mini(Config.QUOTA_START + (generation - 1) / Config.QUOTA_STEP, Config.QUOTA_MAX)


func quota_reached() -> bool:
	return caught >= quota()


## Remet la manche à zéro et place la population actuelle dans le pré.
func _start_round() -> void:
	for hare in hares.get_children():
		hare.queue_free()
	time_left = Config.ROUND_DURATION
	caught = 0
	_miss_cooldown = 0.0
	round_over = false
	hud.hide_end()
	_spawn_hares()


## Les survivants se reproduisent : leurs enfants forment la population suivante.
func _next_generation() -> void:
	population = Evolution.next_generation(population)
	generation += 1
	_start_round()


## Attrape le lièvre situé sous le clic. Un clic dans le vide bloque un court instant.
func _try_catch(point: Vector2) -> void:
	if round_over or _miss_cooldown > 0.0:
		return
	var target: Hare = null
	for hare: Hare in hares.get_children():
		# is_processing : un lièvre déjà attrapé est encore là le temps de son animation.
		# Si deux lièvres se chevauchent, on prend celui de devant (le plus bas).
		if hare.is_processing() and hare.contains(point):
			if target == null or hare.position.y > target.position.y:
				target = hare
	if target == null:
		_miss_cooldown = Config.MISS_COOLDOWN
		return
	target.genome.survival_time = Config.ROUND_DURATION - time_left
	target.catch()
	caught += 1
	score += 1


## Fin de la manche : les lièvres encore en liberté ont survécu jusqu'au bout.
func _end_round() -> void:
	round_over = true
	for hare: Hare in hares.get_children():
		if hare.is_processing():
			hare.genome.survival_time = Config.ROUND_DURATION
			hare.freeze()
	if quota_reached():
		var survivors := population.size() - caught
		hud.show_end(true, "Génération %d : quota atteint !\n%d attrapés, %d survivants\n\nEntrée : génération suivante" % [generation, caught, survivors])
	else:
		var record := "Nouveau record !" if score > best_score else "Record : %d" % best_score
		best_score = maxi(best_score, score)
		hud.show_end(false, "Perdu à la génération %d : %d / %d attrapés\nScore : %d\n%s\n\nEntrée : rejouer" % [generation, caught, quota(), score, record])


## Crée un lièvre par génome, à une position au hasard dans le pré.
func _spawn_hares() -> void:
	var area := Config.FIELD.grow(-Config.FIELD_MARGIN)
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

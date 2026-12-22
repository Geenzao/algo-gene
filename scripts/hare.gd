class_name Hare
extends Node2D
## Un lièvre : un individu de la population. Son apparence vient de son génome.
## Il alterne entre rester immobile (durée donnée par ses gènes) et courir.
## L'origine du nœud est aux pieds du lièvre (pour le tri en Y).

const CELL := 16
## Lignes des spritesheets, dans l'ordre. Le côté est dessiné vers la droite.
const FACINGS: Array[String] = ["down", "up", "side"]
const FRAMES_PER_ROW := 4

## À donner avant d'ajouter le lièvre à la scène.
var genome: Genome
## Pour ne pas s'arrêter à un endroit entièrement caché.
var vegetation: Vegetation

var _facing := "down"
var _running := false
var _target := Vector2.ZERO
var _still_left := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	sprite.sprite_frames = SpriteFrames.new()
	_add_animation("idle", Config.SHEETS + "hare_idle_16x16.png", 3.0)
	_add_animation("run", Config.SHEETS + "hare_run_16x16.png", 12.0)
	var fur := genome.color()
	sprite.set_instance_shader_parameter("fur_color", Vector3(fur.r, fur.g, fur.b))
	sprite.scale = Vector2.ONE * genome.hare_scale()
	_facing = FACINGS.pick_random()
	sprite.flip_h = randf() < 0.5
	sprite.play("idle_" + _facing)
	sprite.frame = randi() % FRAMES_PER_ROW  # pour qu'ils ne bougent pas tous en rythme
	_still_left = randf() * genome.still_time()  # idem pour leur premier départ


func _process(delta: float) -> void:
	if _running:
		position = position.move_toward(_target, Config.HARE_SPEED * delta)
		if position == _target:
			_stop()
	else:
		_still_left -= delta
		if _still_left <= 0.0:
			_run()


## Vrai si le point (en coordonnées du pré) touche le lièvre.
func contains(point: Vector2) -> bool:
	var size := CELL * genome.hare_scale()
	var body := Rect2(position.x - size / 2.0, position.y - size, size, size)
	return body.grow(Config.CLICK_MARGIN).has_point(point)


## Attrapé : il ne bouge plus et disparaît avec une petite animation.
func catch() -> void:
	set_process(false)
	var tween := create_tween()
	tween.tween_property(sprite, "scale", sprite.scale * 1.4, 0.08)
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.15)
	tween.tween_callback(queue_free)


## Fin de manche : il s'arrête là où il est.
func freeze() -> void:
	set_process(false)
	sprite.play("idle_" + _facing)


## Portrait pour l'écran d'évolution : immobile, toujours de profil vers la droite.
func pose() -> void:
	_facing = "side"
	sprite.flip_h = false
	freeze()


## Part vers un point au hasard autour de lui, en restant dans le pré.
func _run() -> void:
	var area := Config.FIELD.grow(-Config.FIELD_MARGIN)
	for attempt in 20:
		var distance := randf_range(Config.MIN_RUN_DISTANCE, Config.MAX_RUN_DISTANCE)
		var step := Vector2.from_angle(randf() * TAU) * distance
		_target = (position + step).clamp(area.position, area.end)
		if not vegetation.hides(_target):
			break
	_running = true
	var direction := _target - position
	if absf(direction.x) >= absf(direction.y):
		_facing = "side"
		sprite.flip_h = direction.x < 0.0
	else:
		_facing = "down" if direction.y > 0.0 else "up"
		sprite.flip_h = false
	sprite.play("run_" + _facing)


func _stop() -> void:
	_running = false
	_still_left = genome.still_time()
	sprite.play("idle_" + _facing)


## Ajoute "<nom>_down", "<nom>_up" et "<nom>_side" à partir d'une feuille à 3 lignes.
func _add_animation(anim: String, sheet: String, fps: float) -> void:
	var texture: Texture2D = load(sheet)
	for row in FACINGS.size():
		var full_name := "%s_%s" % [anim, FACINGS[row]]
		sprite.sprite_frames.add_animation(full_name)
		sprite.sprite_frames.set_animation_speed(full_name, fps)
		for col in FRAMES_PER_ROW:
			var frame := AtlasTexture.new()
			frame.atlas = texture
			frame.region = Rect2(col * CELL, row * CELL, CELL, CELL)
			sprite.sprite_frames.add_frame(full_name, frame)

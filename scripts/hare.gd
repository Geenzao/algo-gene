class_name Hare
extends Node2D
## Un lièvre : un individu de la population. Son apparence vient de son génome.
## L'origine du nœud est aux pieds du lièvre (pour le tri en Y).

const CELL := 16
## Lignes des spritesheets, dans l'ordre. Le côté est dessiné vers la droite.
const FACINGS: Array[String] = ["down", "up", "side"]
const FRAMES_PER_ROW := 4

## À donner avant d'ajouter le lièvre à la scène.
var genome: Genome

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	sprite.sprite_frames = SpriteFrames.new()
	_add_animation("idle", Config.SHEETS + "hare_idle_16x16.png", 3.0)
	var fur := genome.color()
	sprite.set_instance_shader_parameter("fur_color", Vector3(fur.r, fur.g, fur.b))
	sprite.scale = Vector2.ONE * genome.hare_scale()
	sprite.flip_h = randf() < 0.5
	sprite.play("idle_" + FACINGS.pick_random())
	sprite.frame = randi() % FRAMES_PER_ROW  # pour qu'ils ne bougent pas tous en rythme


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

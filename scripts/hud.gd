class_name Hud
extends CanvasLayer
## Affichage : prises et quota, score, chrono, génération et message de fin de manche.

const COLOR_TEXT := Color("f2ead0")
const COLOR_ALERT := Color("e0604c")
const COLOR_SUCCESS := Color("a8d65c")
## Le chrono passe en rouge quand il reste moins de ce temps (s).
const ALERT_TIME := 3.0

@onready var time_label: Label = $Time
@onready var caught_label: Label = $Caught
@onready var miss_label: Label = $Miss
@onready var generation_label: Label = $Generation
@onready var score_label: Label = $Score
@onready var end_panel: Control = $End
@onready var end_label: Label = $End/Message
@onready var intro_panel: Control = $Intro
@onready var evolution_view: EvolutionView = $Evolution


func show_intro(shown: bool) -> void:
	intro_panel.visible = shown


func update_status(time_left: float, caught: int, quota: int, missed: bool) -> void:
	time_label.text = "%.1f s" % time_left
	time_label.modulate = COLOR_ALERT if time_left < ALERT_TIME else COLOR_TEXT
	caught_label.text = "Attrapés : %d / %d" % [caught, quota]
	caught_label.modulate = COLOR_SUCCESS if caught >= quota else COLOR_TEXT
	miss_label.visible = missed


func update_progress(generation: int, score: int) -> void:
	generation_label.text = "Génération %d" % generation
	score_label.text = "Score : %d" % score


func show_defeat(message: String) -> void:
	end_label.text = message
	end_label.modulate = COLOR_ALERT
	end_panel.show()


func show_evolution(title: String, prompt: String, parents: Array[Genome], children: Array[Genome], history: History) -> void:
	evolution_view.open(title, prompt, parents, children, history)


func hide_end() -> void:
	end_panel.hide()
	evolution_view.hide()

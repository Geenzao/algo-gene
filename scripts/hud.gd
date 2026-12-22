class_name Hud
extends CanvasLayer
## Affichage : génération, chrono, lièvres attrapés et message de fin de manche.

const COLOR_TEXT := Color("f2ead0")
const COLOR_ALERT := Color("e0604c")
## Le chrono passe en rouge quand il reste moins de ce temps (s).
const ALERT_TIME := 5.0

@onready var time_label: Label = $Time
@onready var caught_label: Label = $Caught
@onready var miss_label: Label = $Miss
@onready var generation_label: Label = $Generation
@onready var end_panel: Control = $End
@onready var end_label: Label = $End/Message


func update_status(generation: int, time_left: float, caught: int, total: int, missed: bool) -> void:
	generation_label.text = "Génération %d" % generation
	time_label.text = "%.1f s" % time_left
	time_label.modulate = COLOR_ALERT if time_left < ALERT_TIME else COLOR_TEXT
	caught_label.text = "Attrapés : %d / %d" % [caught, total]
	miss_label.visible = missed


func show_end(message: String) -> void:
	end_label.text = message
	end_panel.show()


func hide_end() -> void:
	end_panel.hide()

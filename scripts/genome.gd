class_name Genome
extends RefCounted
## Le chromosome d'un lièvre : une liste de gènes, tous entre 0 et 1.
##
## Avoir tous les gènes dans la même liste et sur la même échelle permet
## d'écrire le croisement et la mutation sans traiter chaque gène à part.

## Rôle de chaque case de la liste.
enum Gene { RED, GREEN, BLUE, SIZE, STILLNESS }

var genes: Array[float] = []
## Temps de survie pendant la manche (s). Il servira de fitness.
var survival_time := 0.0

# Pour l'affichage seulement (vides à la première génération).
## Les deux parents.
var parents: Array[Genome] = []
## Pour chaque gène : 0 s'il vient du premier parent, 1 s'il vient du second.
var origins: Array[int] = []
## Pour chaque gène : a-t-il muté ?
var mutated: Array[bool] = []


## Un individu tiré au hasard (pour la première génération).
static func random() -> Genome:
	var genome := Genome.new()
	for i in Gene.size():
		genome.genes.append(randf())
	return genome


# --- Traduction des gènes en caractéristiques du lièvre ----------------------

func color() -> Color:
	return Color(genes[Gene.RED], genes[Gene.GREEN], genes[Gene.BLUE])


func hare_scale() -> float:
	return lerpf(Config.MIN_HARE_SCALE, Config.MAX_HARE_SCALE, genes[Gene.SIZE])


func still_time() -> float:
	return lerpf(Config.MIN_STILL_TIME, Config.MAX_STILL_TIME, genes[Gene.STILLNESS])

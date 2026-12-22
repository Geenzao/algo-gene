class_name History
## Mesures faites à la fin de chaque génération, pour tracer les courbes.

## Fitness moyenne de la population (s).
var survival: Array[float] = []
## Écart moyen entre la couleur des lièvres et celle du sol (0 = invisible).
var color_gap: Array[float] = []
## Le sol était-il enneigé ?
var snow: Array[bool] = []


func record(population: Array[Genome], snowing: bool) -> void:
	var ground := Config.SNOW_COLOR if snowing else Config.GRASS_COLOR
	var total_survival := 0.0
	var total_gap := 0.0
	for genome in population:
		total_survival += genome.survival_time
		var fur := genome.color()
		total_gap += Vector3(fur.r, fur.g, fur.b).distance_to(Vector3(ground.r, ground.g, ground.b))
	survival.append(total_survival / population.size())
	color_gap.append(total_gap / population.size())
	snow.append(snowing)

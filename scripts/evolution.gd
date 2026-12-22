class_name Evolution
## L'algorithme génétique : fabrique une génération à partir de la précédente.
##
## La fitness est le temps de survie. C'est donc le joueur qui fait la sélection :
## les lièvres qu'il voit en premier sont ceux qui ne se reproduisent pas.


## Sélection, puis croisement et mutation jusqu'à retrouver la taille de départ.
static func next_generation(population: Array[Genome]) -> Array[Genome]:
	var parents := select(population)
	var children: Array[Genome] = []
	while children.size() < population.size():
		# Deux parents différents, tirés au hasard parmi les sélectionnés.
		parents.shuffle()
		var child := crossover(parents[0], parents[1])
		mutate(child)
		children.append(child)
	return children


## 1. Sélection : on garde les individus qui ont survécu le plus longtemps.
static func select(population: Array[Genome]) -> Array[Genome]:
	var ranked := population.duplicate()
	# On mélange avant de trier : les survivants ont tous la même fitness,
	# il ne faut pas favoriser toujours les premiers de la liste.
	ranked.shuffle()
	ranked.sort_custom(func(a: Genome, b: Genome) -> bool: return a.survival_time > b.survival_time)
	return ranked.slice(0, Config.PARENT_COUNT)


## 2. Croisement : chaque gène vient de l'un ou l'autre des parents, à pile ou face.
static func crossover(a: Genome, b: Genome) -> Genome:
	var child := Genome.new()
	for i in a.genes.size():
		child.genes.append(a.genes[i] if randf() < 0.5 else b.genes[i])
	return child


## 3. Mutation : de temps en temps, un gène s'écarte un peu de celui du parent.
static func mutate(genome: Genome) -> void:
	for i in genome.genes.size():
		if randf() < Config.MUTATION_RATE:
			genome.genes[i] = clampf(genome.genes[i] + randfn(0.0, Config.MUTATION_STRENGTH), 0.0, 1.0)

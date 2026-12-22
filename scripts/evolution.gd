class_name Evolution
## L'algorithme génétique : fabrique une génération à partir de la précédente.
##
## La fitness est le temps de survie. C'est donc le joueur qui fait la sélection :
## les lièvres qu'il voit en premier sont ceux qui ne se reproduisent pas.


## 1. Sélection : on garde les individus qui ont survécu le plus longtemps.
static func select(population: Array[Genome]) -> Array[Genome]:
	var ranked := population.duplicate()
	# On mélange avant de trier : les survivants ont tous la même fitness,
	# il ne faut pas favoriser toujours les premiers de la liste.
	ranked.shuffle()
	ranked.sort_custom(func(a: Genome, b: Genome) -> bool: return a.survival_time > b.survival_time)
	return ranked.slice(0, Config.PARENT_COUNT)


## Croisement et mutation, répétés jusqu'à obtenir `count` enfants.
static func reproduce(parents: Array[Genome], count: int) -> Array[Genome]:
	var pool := parents.duplicate()
	for parent in pool:
		parent.parents.clear()  # on oublie les grands-parents, sinon toute la lignée reste en mémoire
	var children: Array[Genome] = []
	while children.size() < count:
		# Deux parents différents, tirés au hasard parmi les sélectionnés.
		pool.shuffle()
		var child := crossover(pool[0], pool[1])
		mutate(child)
		children.append(child)
	return children


## 2. Croisement : chaque gène vient de l'un ou l'autre des parents, à pile ou face.
static func crossover(a: Genome, b: Genome) -> Genome:
	var child := Genome.new()
	child.parents = [a, b]
	for i in a.genes.size():
		var origin := randi() % 2
		child.origins.append(origin)
		child.genes.append(child.parents[origin].genes[i])
	return child


## 3. Mutation : de temps en temps, un gène est remplacé par une valeur au hasard.
## Avec de petites variations, une population déjà toute verte resterait bloquée :
## elle ne se réadapterait presque pas quand la neige arrive.
static func mutate(genome: Genome) -> void:
	for i in genome.genes.size():
		var mutates := randf() < Config.MUTATION_RATE
		genome.mutated.append(mutates)
		if mutates:
			genome.genes[i] = randf()

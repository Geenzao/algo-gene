class_name Config
## Réglages globaux du jeu, regroupés ici pour jouer facilement avec.

# --- Affichage ---
## Dossier des spritesheets Fellwatch (Art: Whitecoat Pixels, Fellwatch).
const SHEETS := "res://assets/fellwatch/"
## Les tuiles du pré font 16x16 : on les affiche en x2.
const TILE_SCALE := 2.0

# --- Terrain ---
## Le pré, aligné sur une grille de 32 px. La bande du haut est gardée pour le HUD.
const FIELD := Rect2(32, 64, 1216, 640)
## Couleurs dominantes de l'herbe et de la neige. Servent à mesurer le camouflage pour la courbe :
## l'algorithme génétique, lui, ne les connaît pas.
const GRASS_COLOR := Color("58893c")
const SNOW_COLOR := Color("dbe1e3")
## Le pré alterne entre herbe et neige toutes les SEASON_LENGTH générations.
const SEASON_LENGTH := 6

# --- Population ---
const POPULATION_SIZE := 20

# --- Ce que valent les gènes une fois traduits (un gène est entre 0 et 1) ---
## Échelle du sprite. Le minimum évite des lièvres trop petits pour être cliqués.
const MIN_HARE_SCALE := 2.0
const MAX_HARE_SCALE := 4.0
## Temps passé immobile entre deux déplacements (s).
const MIN_STILL_TIME := 0.5
const MAX_STILL_TIME := 6.0

# --- Chasse ---
## Durée d'une manche (s).
const ROUND_DURATION := 10.0
## Après un clic dans le vide, on ne peut plus attraper pendant ce temps (s) :
## sinon il suffirait de cliquer partout sans regarder.
const MISS_COOLDOWN := 0.6
## Quota : nombre de lièvres à attraper pour passer à la génération suivante.
const QUOTA_START := 5
## Le quota augmente de 1 toutes les QUOTA_STEP générations, jusqu'à QUOTA_MAX.
const QUOTA_STEP := 2
const QUOTA_MAX := 15
## Marge autour du lièvre qui compte encore comme touchée (px).
const CLICK_MARGIN := 4.0

# --- Déplacement des lièvres ---
const HARE_SPEED := 130.0
const MIN_RUN_DISTANCE := 60.0
const MAX_RUN_DISTANCE := 180.0
## Distance minimale entre un lièvre et le bord du pré (la même pour tous).
const FIELD_MARGIN := 64.0

# --- Algorithme génétique ---
## Nombre d'individus sélectionnés pour se reproduire.
const PARENT_COUNT := 6
## Probabilité qu'un gène mute. Le cours conseille 0,001 à 0,01, mais avec
## 20 individus de 5 gènes (100 gènes) il n'y aurait presque jamais de mutation.
const MUTATION_RATE := 0.1

# --- Végétation (cache une partie des lièvres) ---
const TREE_COUNT := 5
const BOULDER_COUNT := 4
## Bruyères, fougères et hautes herbes.
const PLANT_COUNT := 70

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

# --- Population ---
const POPULATION_SIZE := 20

# --- Ce que valent les gènes une fois traduits (un gène est entre 0 et 1) ---
## Échelle du sprite. Le minimum évite des lièvres trop petits pour être cliqués.
const MIN_HARE_SCALE := 2.0
const MAX_HARE_SCALE := 4.0
## Temps passé immobile entre deux déplacements (s).
const MIN_STILL_TIME := 0.5
const MAX_STILL_TIME := 6.0

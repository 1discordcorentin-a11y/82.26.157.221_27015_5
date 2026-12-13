-- oink.industries
-- lua source: addons/mrp_sondage/lua/mrp_sondage/sh_settings.lua









local S = MRP_Sondage

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(S.PrivGerer, "superadmin",
		"Sondages : créer, modifier, activer, retirer, remettre les résultats à zéro")
	MRP.RegisterPrivilege(S.PrivResultats, "admin",
		"Sondages : voir les résultats et les commentaires des joueurs")
end

if not MRP.Settings then return end

local Set = MRP.Settings

Set.Addon(S.ID, "Sondages",
	"Quelques questions proposées aux joueurs à leur arrivée, contre une récompense.", "message",
	{ domaine = "serveur" })

local function reg(def) Set.Register(S.ID, def) end

reg({
	key = "edit", type = "action",
	label = "Sondages et résultats",
	help = "Créer un sondage, ses questions et sa récompense, l'activer, le retirer. "
		.. "Les résultats (réponses en barres, commentaires) sont dans la même fenêtre.",
	button = "Ouvrir l'éditeur", icon = "edit", variant = "primary",
	keywords = { "sondage", "question", "avis", "résultats", "commentaire" },
	onClick = CLIENT and function() S.OuvrirEditeur() end or nil,
})

reg({
	key = "enabled", type = "bool", default = true,
	label = "Proposer les sondages",
	help = "Coupé : plus aucun sondage ne s'ouvre à la connexion et aucune réponse n'est acceptée. "
		.. "Les badges déjà gagnés restent.",
})

reg({
	key = "delai", type = "number", default = 5, min = 0, max = 60, decimals = 0, suffix = " s",
	label = "Délai avant affichage",
	help = "Compté une fois le joueur en jeu, après la cinématique, l'écran de personnage et les fenêtres d'arrivée "
		.. "qui passent avant (nouveautés, compte Discord). Le rang se règle dans mrp_config > Socle.",
})

reg({
	key = "argent_max", type = "number", default = 50000, min = 0, max = 1000000, decimals = 0, suffix = " $",
	label = "Récompense maximale",
	help = "Plafond de l'argent qu'un sondage peut donner. L'éditeur refuse au-dessus, "
		.. "et un sondage déjà réglé plus haut ne verse que ce plafond.",
})

Set.Section(S.ID, "badge", "Badge au tableau des scores",
	"Un sondage peut donner un badge (son texte se règle dans l'éditeur). Le joueur porte celui de son dernier sondage.")

reg({
	key = "badge", type = "bool", default = true,
	label = "Afficher les badges",
	help = "Coupé : les badges des sondages disparaissent du tableau des scores (rien n'est effacé).",
})

reg({
	key = "badge_jours", type = "number", default = 30, min = 0, max = 365, decimals = 0, suffix = " jours",
	label = "Durée du badge",
	help = "Compté depuis la réponse. 0 : le badge reste toujours.",
})

reg({
	key = "badge_icone", type = "choice", default = "clipboard",
	choices = {
		{ value = "clipboard", label = "Bloc-notes" },
		{ value = "speech_left", label = "Bulle" },
		{ value = "bulb", label = "Ampoule" },
		{ value = "thumbsup", label = "Pouce levé" },
		{ value = "star_struck", label = "Étoiles" },
		{ value = "medal", label = "Médaille" },
		{ value = "sparkles", label = "Étincelles" },
	},
	label = "Icône du badge",
	help = "L'émoticône posée devant le texte du badge.",
})


-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/sh_settings.lua











MRP_ViewFX = MRP_ViewFX or {}

local ID = "mrp_viewfx"






local DEFS = {
	{ key = "_s.marche", type = "section", label = "Marche",
		help = "Le balancement de la tête quand on se déplace." },

	{ key = "bob_enabled", type = "bool", default = true,
		label = "Balancement de la tête",
		help = "Décoché, la caméra ne bouge plus en marchant, pour personne. Chaque joueur peut aussi le couper pour lui seul (fenêtre Touches, section Vue)." },

	{ key = "bob_intensity", type = "number", default = 1, min = 0, max = 5, decimals = 2,
		label = "Intensité du balancement",
		help = "Amplitude du mouvement de la tête (cl_cbob_intensity de cBobbing, ici pour tout le serveur). 1 est le réglage d'origine : environ 0,3 u à l'arrêt, 1,7 u en marchant, 2,4 u en courant. 0 revient à couper." },

	{ key = "bob_rate", type = "number", default = 1, min = 0.1, max = 5, decimals = 2,
		label = "Cadence du balancement",
		help = "Multiplie la vitesse à laquelle le balancement se répète (cl_cbob_rate). À 1, 0,15 cycle par seconde à l'arrêt, 1,4 en marchant, 1,75 en courant." },

	{ key = "bob_compensation", type = "number", default = 1, min = 0, max = 5, decimals = 2,
		label = "Compensation du regard",
		help = "La vue se retourne vers ce qu'elle fixait pendant que la tête bouge (2° au plus), comme l'œil qui se stabilise (cl_cbob_compensation). 0 laisse la vue suivre la tête ; au-dessus de 1, elle tourne plus que nécessaire." },

	{ key = "bob_ads", type = "number", default = 1, min = 0, max = 1, decimals = 2,
		label = "Part gardée en visant",
		help = "Au viseur complet d'une arme TFA. 1 garde tout, comme cBobbing ; plus bas, la mire bouge moins. Le fondu suit l'animation de visée." },

	{ key = "mw_walk_cam", type = "number", default = 0, min = 0, max = 1, decimals = 2,
		label = "Caméra des armes MW19 en marchant",
		help = "Part gardée des mouvements de caméra que les armes MW19 animent d'elles-mêmes en marchant et en courant (le gros rebond de la course). Rechargement, sortie, inspection et tir gardent toujours les leurs. 0 les retire, 1 est le jeu d'origine." },

	 

	{ key = "_s.tir", type = "section", label = "Tir et course",
		help = "Le coup de chaque balle tirée, et l'ouverture de la vue en sprint." },

	{ key = "fire_kick", type = "number", default = 1.5, min = 0, max = 5, decimals = 1,
		label = "Dézoom au tir",
		help = "Ouverture ajoutée par un coup de puissance moyenne (30 dégâts), en degrés. Un fusil à pompe ou un sniper pousse jusqu'à trois fois plus. 0 le coupe." },

	{ key = "fire_shake", type = "number", default = 0.5, min = 0, max = 3, decimals = 2,
		label = "Secousse au tir",
		help = "Tremblement bref de la caméra, surtout en roulis, en degrés pour un coup moyen. La visée réelle n'en dépend pas." },

	{ key = "fire_ads", type = "number", default = 0.35, min = 0, max = 1, decimals = 2,
		label = "Part gardée au viseur (tir)",
		help = "Du dézoom et de la secousse, au viseur complet. Bas, la lunette reste lisible." },

	{ key = "sprint_fov", type = "number", default = 5, min = 0, max = 12, decimals = 1,
		label = "Ouverture en courant",
		help = "Degrés ajoutés au champ de vision en sprint, qui s'ouvrent et se referment en douceur. Coupé en visant. 0 le coupe." },

	 

	{ key = "_s.salve", type = "section", label = "Longue salve",
		help = "Tenir la détente longtemps : la vue zoome peu à peu et le noir gagne les bords de l'écran." },

	{ key = "focus_zoom", type = "number", default = 10, min = 0, max = 25, decimals = 1,
		label = "Zoom progressif",
		help = "Degrés retirés au champ de vision au plus fort d'une longue salve : plus on tient la détente, plus la vue se resserre sur le tir. Un tiers seulement au viseur. 0 le coupe." },

	{ key = "focus_dark", type = "number", default = 0.6, min = 0, max = 1, decimals = 2,
		label = "Noir des bords",
		help = "Opacité du noir qui gagne les bords de l'écran au plus fort de la salve. 1 : noir presque plein au ras du bord ; 0 le coupe, le zoom et l'image ternie restent." },

	{ key = "focus_tunnel", type = "number", default = 24, min = 5, max = 45, decimals = 0, suffix = " %",
		label = "Largeur du tunnel",
		help = "Jusqu'où le noir avance depuis chaque bord, en part de la largeur de l'écran (un peu plus en hauteur). Petit : un simple liseré ; grand : il ne reste qu'une fenêtre au centre." },

	{ key = "focus_dim", type = "number", default = 0.6, min = 0, max = 1, decimals = 2,
		label = "Image ternie",
		help = "Toute l'image, pas seulement les bords : un peu plus sombre, plus contrastée et moins colorée au plus fort de la salve. 0 garde l'image intacte." },

	{ key = "focus_start", type = "number", default = 5, min = 1, max = 30, decimals = 0,
		label = "Début de l'effet (balles)",
		help = "Tirs d'affilée avant que l'effet commence. Une salve s'arrête dès qu'on lâche la détente un tiers de seconde." },

	{ key = "focus_full", type = "number", default = 25, min = 2, max = 100, decimals = 0,
		label = "Effet au maximum (balles)",
		help = "Tirs d'affilée pour atteindre le zoom, le noir et l'image ternie complets." },

	{ key = "focus_fall", type = "number", default = 1.2, min = 0.2, max = 4, decimals = 1, suffix = " s",
		label = "Retour à la normale",
		help = "Temps pour que la vue se rouvre et que le noir s'en aille, une fois la détente lâchée." },

	{ key = "try_focus", type = "action",
		label = "Essayer une longue salve",
		help = "Trois secondes de tir continu simulées, sur votre écran seulement.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("salve") end or nil },

	 

	{ key = "_s.kills", type = "section", label = "Moments forts des kills",
		help = "Les tampons qui saluent un beau kill." },

	{ key = "kill_enabled", type = "bool", default = true,
		label = "Moments forts des kills",
		help = "Petits tampons en haut de l'écran du tueur : Headshot, Double kill, Triple kill, Longue distance, Revanche, Série... Un kill sans rien de remarquable n'affiche rien." },

	{ key = "kill_window", type = "number", default = 4, min = 1, max = 15, decimals = 1,
		label = "Délai entre deux kills d'une chaîne",
		help = "En secondes. Un kill moins longtemps après le précédent fait Double kill, puis Triple, Quadruple, Carnage." },

	{ key = "kill_far", type = "number", default = 2500, min = 500, max = 10000, decimals = 0,
		label = "Distance d'un kill à longue distance",
		help = "En unités (2500 font environ 48 m)." },

	{ key = "try_kill", type = "action",
		label = "Essayer un moment fort",
		help = "Un Triple kill en pleine tête, sur votre écran seulement.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("kill") end or nil },

	 

	{ key = "_s.impacts", type = "section", label = "Coups reçus",
		help = "La tête qui part et le bord rouge quand on est touché." },

	{ key = "hit_enabled", type = "bool", default = true,
		label = "Réaction aux impacts",
		help = "La tête part du côté d'où vient le coup et le bord de l'écran rougit. Décoché, le serveur n'envoie plus rien." },

	{ key = "hit_kick", type = "number", default = 2.5, min = 0, max = 8, decimals = 1,
		label = "Recul de la tête touchée",
		help = "En degrés, pour 25 dégâts reçus. Visuel seulement : la visée réelle ne bouge pas." },

	{ key = "hit_vignette", type = "number", default = 0.6, min = 0, max = 1, decimals = 2,
		label = "Rougeur du bord de l'écran",
		help = "Opacité maximale, du côté du tireur. 0 la coupe." },

	{ key = "try_hit", type = "action",
		label = "Essayer un coup reçu",
		help = "Un coup de 25 venu de la droite, sur votre écran seulement. Même effet qu'en jeu, joué une demi-seconde après le clic.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("coup") end or nil },

	{ key = "try_blast", type = "action",
		label = "Essayer une explosion",
		help = "Une explosion de face, sur votre écran seulement.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("explosion") end or nil },

	 

	{ key = "_s.frolement", type = "section", label = "Balles qui frôlent",
		help = "Ce qu'on ressent sous le feu ennemi." },

	{ key = "near_enabled", type = "bool", default = true,
		label = "Balles qui frôlent",
		help = "Claquement, secousse et léger flou quand une balle ennemie passe près de la tête. Décoché, le serveur ne les cherche plus." },

	{ key = "near_radius", type = "number", default = 64, min = 24, max = 160, decimals = 0,
		label = "Distance de frôlement",
		help = "En unités, entre la trajectoire et la tête. 64 fait à peu près un mètre et demi." },

	{ key = "near_shake", type = "number", default = 0.8, min = 0, max = 4, decimals = 2,
		label = "Secousse au frôlement",
		help = "En degrés, pour une balle qui passe au ras de la tête." },

	{ key = "near_blur", type = "number", default = 0.5, min = 0, max = 1, decimals = 2,
		label = "Flou sous le feu",
		help = "Monte avec les balles qui passent, retombe en deux secondes. Reste léger : le centre de l'écran doit rester lisible. 0 le coupe." },

	{ key = "try_near", type = "action",
		label = "Essayer une balle qui frôle",
		help = "Une balle qui passe près de l'oreille gauche, sur votre écran seulement.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("frolement") end or nil },

	{ key = "try_burst", type = "action",
		label = "Essayer une rafale",
		help = "Huit balles des deux côtés en une demi-seconde : le trouble s'accumule, puis retombe.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("rafale") end or nil },

	 

	{ key = "_s.sante", type = "section", label = "Santé basse",
		help = "Couleurs ternies et battement de cœur quand la vie baisse." },

	{ key = "low_threshold", type = "number", default = 30, min = 5, max = 60, decimals = 0,
		label = "Seuil de santé basse",
		help = "En pourcentage de la santé maximale. Les effets montent à mesure qu'on descend dessous." },

	{ key = "low_desat", type = "number", default = 0.6, min = 0, max = 1, decimals = 2,
		label = "Couleurs ternies",
		help = "Part de couleur retirée au plus bas. 0 garde les couleurs." },

	{ key = "low_heartbeat", type = "bool", default = true,
		label = "Battement de cœur",
		help = "De plus en plus rapide à mesure que la santé baisse." },

	{ key = "try_low", type = "action",
		label = "Essayer la santé basse",
		help = "Quatre secondes comme à 15 % de vie, sur votre écran seulement. Hors du menu : mrp_viewfx_essai en console.",
		button = "Essayer", icon = "eye",
		onClick = CLIENT and function() MRP_ViewFX.Preview("sante") end or nil },

	 

	{ key = "_s.tp", type = "section", label = "Troisième personne",
		help = "La vue extérieure et ses garde-fous." },

	{ key = "tp_enabled", type = "bool", default = true,
		label = "Vue à la troisième personne",
		help = "Autorise la touche de vue extérieure (fenêtre Touches, section Vue). Décoché, la touche ne fait plus rien et ceux qui y sont reviennent dans leurs yeux." },

	{ key = "tp_distance", type = "number", default = 70, min = 40, max = 110, decimals = 0,
		label = "Recul de la caméra",
		help = "En unités, derrière la tête. Un mur rapproche la caméra : elle ne passe jamais au travers." },

	{ key = "tp_side", type = "number", default = 16, min = 0, max = 28, decimals = 0,
		label = "Décalage d'épaule",
		help = "En unités, sur le côté. Plus il est grand, plus on voit loin derrière un angle de mur : les joueurs que vos yeux ne voient pas restent de toute façon cachés (anti-peek)." },

	{ key = "tp_up", type = "number", default = 4, min = 0, max = 10, decimals = 0,
		label = "Hauteur de la caméra",
		help = "En unités, au-dessus des yeux. C'est aussi la hauteur maximale : en regardant vers le bas, la caméra ne s'élève pas, sinon on verrait par-dessus un muret." },

	{ key = "tp_firearm", type = "choice", default = "ads",
		choices = {
			{ value = "ads", label = "Retour aux yeux en visant" },
			{ value = "forbid", label = "Interdite arme à feu en main" },
			{ value = "allow", label = "Toujours permise" },
		},
		label = "Troisième personne et armes à feu",
		help = "Retour aux yeux en visant : on peut tirer à la hanche de l'extérieur, mais viser repasse à la première personne, le temps de la visée." },

	{ key = "tp_antipeek", type = "bool", default = true,
		label = "Anti-peek",
		help = "En troisième personne, un joueur que vos yeux ne peuvent pas voir (derrière un mur, un angle, une porte) n'est pas dessiné. Empêche d'espionner par-dessus les obstacles grâce à la caméra." },
}

local BY_KEY = {}

for _, def in ipairs(DEFS) do BY_KEY[def.key] = def end

if MRP and MRP.Settings then
	MRP.Settings.Addon(ID, "Effets de caméra",
		"Ce que la caméra ressent en vue à la première personne : la marche (modèle cBobbing), le tir, les coups reçus.", "eye")

	for _, def in ipairs(DEFS) do MRP.Settings.Register(ID, def) end
end

 
 
function MRP_ViewFX.Get(key)
	local def = BY_KEY[key]
	if not def then return nil end

	local v = MRP and MRP.Settings and MRP.Settings.Get(ID, key)
	if v == nil then v = def.default end

	if def.type == "action" or def.type == "section" then return nil end
	if def.type == "choice" then return v end
	if def.type == "bool" then return v ~= false end

	v = tonumber(v) or def.default

	 
	if v ~= v then v = def.default end

	return math.Clamp(v, def.min, def.max)
end


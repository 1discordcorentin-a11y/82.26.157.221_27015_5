-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_settings.lua








local C = MRP_Chasse
local ID = C.ID

MRP.Settings.Addon(ID, "Chasse", "Zones de chasse, gibier, fusil, dépeçage et comptoir du gibier", "target")
MRP.RegisterPrivilege(C.Privilege, "superadmin", "Gérer la chasse (zones, comptoir, licences)")

 
 
local R = MRP.Settings.Reader(ID)

local function reg(def) MRP.Settings.Register(ID, def) end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

MRP.Settings.PoseButton(ID,
	"Le comptoir du gibier se pose, se déplace et se retire dans l'éditeur de pose ({touche:@mrp_pose}). Les zones de chasse se tracent avec leur outil (bouton ci-dessous, ou la carte « Zones de chasse » de l'éditeur).")

 
 
 
 

MRP.Settings.Section(ID, "entretien", "Entretien", "Gestes du staff.")

 
 
local function staff(...)
	local args = { ... }
	return SERVER and function(ply) C.StaffCommand(ply, args) end or nil
end

reg({ key = "act_outil", type = "action",
	label = "Outil de tracé des zones",
	help = "Clic gauche : un point au sol. Clic droit : retirer le dernier. {touche:+use} : saisir un point, en ajouter un au milieu d'un côté, ou reprendre une zone existante. {touche:+reload} : enregistrer, puis régler la zone. Sprint tenu : sans aimant.",
	button = "Prendre l'outil", icon = "edit", variant = "primary",
	onClick = CLIENT and function() RunConsoleCommand("mrp_chasse_trace") end or nil })

reg({ key = "act_zones", type = "action",
	label = "Zones de chasse",
	help = "Chaque zone tracée : son nom, ses espèces (fréquence, rareté, heures) et le nombre de bêtes en même temps. Sans aller sur place.",
	button = "Ouvrir", icon = "layers", variant = "secondary",
	onClick = CLIENT and function() if C.OuvrirZones then C.OuvrirZones() end end or nil })

reg({ key = "act_catalogue", type = "action",
	label = "Catalogue du gibier",
	help = "Toutes les espèces et tout ce qui les règle : modèle, animations, gabarit, comportement, sons, prix. Ajouter, dupliquer, couper ou retirer une bête.",
	button = "Ouvrir", icon = "layers", variant = "primary",
	onClick = CLIENT and function() if C.OuvrirCatalogue then C.OuvrirCatalogue() end end or nil })

reg({ key = "act_clear", type = "action",
	label = "Retirer tout le gibier",
	help = "Retire les animaux vivants et les carcasses de toutes les zones. Ils reviennent seuls tant qu'un chasseur est en zone.",
	button = "Retirer", icon = "trash", variant = "secondary",
	privilege = C.Privilege, run = staff("vider") })

reg({ key = "act_spawn", type = "action",
	label = "Faire venir du gibier dans la zone où je suis",
	help = "Pour essayer : remplit la zone jusqu'au nombre d'animaux réglé, sans attendre.",
	button = "Faire venir", icon = "plus", variant = "ghost",
	privilege = C.Privilege, run = staff("remplir") })

reg({ key = "act_licence", type = "action",
	label = "Rendre sa licence au chasseur visé",
	help = "Lève la suspension de licence (et remet à zéro ses tirs sur des joueurs) du chasseur que vous regardez.",
	button = "Rendre", icon = "check", variant = "ghost",
	privilege = C.Privilege, run = staff("licence") })

reg({ key = "act_list", type = "action",
	label = "Ce qui est posé",
	help = "Zones de chasse et comptoirs de la carte, animaux en jeu, chasseurs suspendus.",
	button = "Voir", icon = "eye", variant = "ghost",
	privilege = C.Privilege, run = staff("liste") })

 
 
 

MRP.Settings.Section(ID, "general", "Général")

reg({ key = "enabled", type = "bool", default = true,
	label = "Chasse active",
	help = "Coupée : plus de gibier, le fusil ne tire plus, le comptoir n'achète plus." })

num("max_par_zone", 6, 1, 30, "Nouvelle zone : animaux vivants en même temps",
	"La valeur de départ d'une zone tracée ; chaque zone a ensuite la sienne (réglages de la zone). Avant les appeaux du chasseur présent le mieux équipé.")
num("max_total", 24, 1, 80, "Animaux vivants sur la carte, au plus")
num("spawn_delai", 9, 1, 120, "Nouvelle zone : un animal de plus toutes les (s)",
	"La valeur de départ d'une zone tracée ; chaque zone a ensuite la sienne.")
num("spawn_dist", 900, 200, 4000, "Apparition : distance minimale de tout chasseur (unités)",
	"Le gibier n'apparaît jamais sous le nez d'un chasseur.")
num("presence_marge", 1500, 0, 6000, "Chasseur « présent » jusqu'à cette distance hors du bord de la zone (unités)")
num("vide_delai", 60, 5, 1200, "Zone sans chasseur : le gibier s'en va après (s)")
num("pelage_pm", 6, 0, 100, "Pelage albinos ou mélanique : chances sur 1000, chacun",
	"Espèces à trophée seulement (fiche du catalogue). Les appeaux multiplient.", 1)
num("pelage_mult", 2.5, 1, 20, "Pelage rare : la pièce vaut × cette valeur", nil, 1)
 
 
 

MRP.Settings.Section(ID, "carabine", "Fusils de chasse",
	"Quatre armes du pack MW19 (Browning, Lee-Enfield, Remington 700, arbalète), sans aucun dégât pour les joueurs : elles ne tirent qu'en zone et ne blessent que le gibier. Chaque valeur est celle du Browning nu ; chaque fusil la multiplie (portée, dégâts…), puis ses améliorations.")

num("degats", 100, 1, 1000, "Dégâts d'une balle", "Écureuil 15 PV ; lapin 25 ; canard 30 ; renard 50 ; coyote 70 ; sanglier 140 ; loup 160. Tête : × 2. Les munitions le multiplient.")
num("cadence", 0.3, 0.1, 6, "Au moins entre deux tirs (s)", "Garde-fou du serveur, pour le Browning. Lee-Enfield × 3, Remington × 3,5, arbalète × 5.", 2)
num("portee", 2600, 500, 20000, "Portée (unités)", "Le canon la multiplie.")
 
 
 
 
 
num("dispersion_nu", 0.8, 0, 15, "Dispersion d'un fusil nu, en visant immobile (degrés)",
	"Le fusil sans aucune amélioration tire large : il faut se rapprocher. À la hanche : × 4. En marchant : × 2.", 2)
num("dispersion_fin", 0.3, 0, 15, "Dispersion une fois canon, munitions, lunette et crosse au maximum (degrés)",
	"Chaque niveau acheté de ces quatre améliorations rapproche de cette valeur, à parts égales.", 2)
num("balancement_nu", 1.4, 0, 10, "Balancement de la visée, debout (degrés)",
	"Accroupi : × 0,5. Allongé : × 0,22. En marchant : × 2,2. Souffle retenu : × 0,12. Hors d'haleine : jusqu'à × 3. La crosse le multiplie.", 2)
num("souffle_duree", 4, 0.5, 30, "Souffle retenu (s)", "Touche de sprint ({touche:+speed}) en visant. Le sang-froid le multiplie.", 1)
num("ident_portee", 1100, 0, 20000, "Une bête se reconnaît dans le viseur jusqu'à (unités)",
	"Nom et rareté sous le réticule. La lunette multiplie la distance ; dès la lunette 4×, le poids est estimé.")
num("bruit", 2600, 0, 10000, "Un tir alerte le gibier jusqu'à (unités)", "Le modérateur de son le multiplie.")
num("saignement", 14, 0, 200, "Bête blessée : points de vie perdus par seconde",
	"Une bête touchée mais debout s'enfuit en saignant, et tombe un peu plus loin : on la suit à la trace.")

 
 
 

MRP.Settings.Section(ID, "appeau", "Trompe de chasse",
	"Un outil à part, donné avec le métier. Clic gauche : l'appel (le gibier s'arrête, une bête curieuse s'approche). Clic droit : le ralliement, que les autres joueurs entendent de loin. L'amélioration « Appeaux » multiplie le rayon.")

num("appeau_rayon", 1100, 100, 6000, "Rayon de l'appel (unités)")
num("appeau_delai", 25, 3, 600, "Entre deux appels (s)")
num("appeau_duree", 6, 1, 30, "Le gibier qui l'entend s'arrête et tend l'oreille (s)")
num("approche_dist", 350, 0, 2000, "Une bête curieuse s'approche de (unités)", "Seulement les espèces cochées « curieuse » au catalogue.")
num("appel_portee", 2500, 300, 20000, "Les joueurs entendent l'appel jusqu'à (unités)",
	"Le gibier, lui, répond dans le rayon de l'appel ci-dessus.")
num("ralliement_portee", 6000, 500, 20000, "Le ralliement s'entend jusqu'à (unités)")
num("trompe_volume", 0.7, 0.05, 1, "Volume de la trompe entendue par les autres",
	"Tout près ; il s'éteint ensuite jusqu'à la portée (appel ou ralliement). Le sonneur entend toujours la sienne à plein.", 2)
num("trompe_delai", 6, 1, 120, "Entre deux ralliements (s)")

MRP.Settings.Section(ID, "munitions", "Munitions",
	"Au coffre du pick-up de chasse : une boîte de munitions, pour le métier Chasseur seulement. Tous les fusils (arbalète comprise) partagent la même munition.")

num("munitions_boite", 10, 1, 100, "Munitions par boîte")
num("munitions_prix", 250, 0, 100000, "Prix d'une boîte ($)")
num("munitions_max", 60, 1, 500, "Munitions portées, au plus")
num("munitions_depart", 10, 0, 500, "Munitions données à chaque vie (dotation de départ)",
	"Le chasseur en a au moins autant en prenant le métier ou en réapparaissant ; le reste s'achète au comptoir.")

MRP.Settings.Section(ID, "jumelles", "Jumelles",
	"Données avec le métier. Clic droit : regarder dedans ; clic gauche : marquer la bête visée. Une bête marquée garde son contour à l'écran du chasseur, même à travers les arbres, et sa pièce vaut un peu plus s'il l'abat et la dépèce.")

num("jumelles_zoom", 6, 2, 15, "Grossissement")
num("jumelles_portee", 7000, 500, 20000, "Portée du marquage (unités)")
num("jumelles_bonus", 5, 0, 50, "Bonus à la vente d'une bête marquée (%)")
num("jumelles_duree", 180, 10, 1800, "Une marque dure (s)")
num("jumelles_max", 4, 1, 12, "Bêtes marquées à la fois, au plus")

 
 
 

MRP.Settings.Section(ID, "joueurs", "Joueurs touchés",
	"Un joueur touché ne meurt pas : il tombe au sol, puis reste un moment intouchable. Chaque tir sur un joueur est journalisé.")

num("rag_duree", 4, 1, 20, "Au sol pendant (s)")
num("immunite", 10, 0, 120, "Intouchable ensuite pendant (s)")
num("licence_seuil", 3, 1, 20, "Joueurs touchés avant suspension de la licence")
num("licence_fenetre", 30, 1, 600, "… sur une période de (minutes)")
num("licence_suspension", 15, 1, 600, "Licence suspendue pendant (minutes)")

 
 
 

MRP.Settings.Section(ID, "prelevement", "Dépeçage et gibecière",
	"Au couteau : un coup pour saigner la bête, puis clic tenu et va-et-vient à la souris (ou gauche/droite) pour retirer la peau ; le gros gibier demande un dernier coup pour la tête, qui rejoint la salle des trophées.")

num("depec_coups", 8, 2, 40, "Va-et-vient pour retirer une peau",
	"Petit gibier : ce nombre. Chevreuil : × 1,4. Sanglier et cerf : × 1,8.")
num("depec_ampleur", 40, 5, 400, "Ampleur d'un va-et-vient (souris)",
	"Mouvement de souris à faire dans un sens avant de compter un passage de lame.")
num("depec_rythme", 0.22, 0, 1.5, "Un passage plus rapide que (s) déchire la peau",
	"Se précipiter abîme la peau : sa valeur baisse.", 2)
num("depec_peau_min", 0.35, 0, 1, "Peau toute déchirée : × cette valeur", "Une peau sans déchirure vaut son plein prix.", 2)
reg({ key = "sang", type = "bool", default = true,
	label = "Sang au dépeçage",
	help = "Gerbes, éclaboussures et taches au sol. Coupé : seulement les sons." })
num("carcasse_duree", 240, 30, 3600, "Une bête abattue reste au sol (s)")
num("priorite", 60, 0, 600, "Seul le tireur peut la dépecer pendant (s)",
	"Ensuite, n'importe quel chasseur (à deux, on se partage le travail).")
num("gibeciere", 12, 1, 60, "Places dans la gibecière",
	"Chaque espèce en prend autant que sa fiche le dit (catalogue). Elle se vide au comptoir ; elle se perd à la mort ou en changeant de métier.")
num("xp_bete", 10, 0, 1000, "XP par pièce vendue")

 
 
 

function C.Num(key) return R.Num(key) end

function C.Int(key) return R.Int(key) end

function C.Enabled() return MRP.Settings.Get(ID, "enabled") ~= false end

 
 
function C.Valeur(espece, poids, pelage, qualite)
	local e = isstring(espece) and C.ParId[espece] or espece
	if not e then return 0 end

	local peau = e.peau or 0
	if qualite then peau = peau * Lerp(math.Clamp(qualite, 0, 1), C.Num("depec_peau_min"), 1) end

	local v = (poids or 0) * (e.prix_kg or 0) + peau
	if pelage then v = v * C.Num("pelage_mult") end

	return math.max(0, math.Round(v))
end


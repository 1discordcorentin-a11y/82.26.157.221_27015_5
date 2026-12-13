-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/sh_settings.lua















MRP_Inventory = MRP_Inventory or {}

local CFG = MRP_Inventory.Config

 
 
 

MRP.Settings.Addon("mrp_inventory", "Inventaire",
	"Ce que le joueur transporte sur lui, et l'arme qui l'ouvre.", "license")

 
 
 

 
local function entityOptions()
	local out = {}

	for class, t in pairs(scripted_ents.GetList()) do
		local tbl = istable(t) and (t.t or t) or {}
		local name = isstring(tbl.PrintName) and tbl.PrintName ~= "" and tbl.PrintName or class

		out[#out + 1] = { value = string.lower(class), label = name .. " (" .. class .. ")", suggest = name }
	end

	table.sort(out, function(a, b) return a.label < b.label end)

	return out
end

 
local function weaponOptions()
	local out = {}

	for _, w in ipairs(weapons.GetList()) do
		local class = istable(w) and w.ClassName

		if isstring(class) and class ~= "" then
			local name = isstring(w.PrintName) and w.PrintName ~= "" and w.PrintName or class
			out[#out + 1] = { value = string.lower(class), label = name .. " (" .. class .. ")", suggest = name }
		end
	end

	table.sort(out, function(a, b) return a.label < b.label end)

	return out
end

local function reg(def) MRP.Settings.Register("mrp_inventory", def) end
local function section(id, label, help) MRP.Settings.Section("mrp_inventory", id, label, help) end

 
 
MRP.Settings.PoseButton("mrp_inventory", "Les coffres de banque se posent, se déplacent, se renomment " ..
	"et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer l'inventaire",
	help = "Décoché, plus rien ne se range ni ne se sort. Le contenu déjà en base est conservé." })

reg({ key = "slots", type = "number", default = 12, min = 1, max = CFG.MaxSlots, decimals = 0,
	label = "Emplacements",
	help = "Un objet par emplacement, sans empilement. Réduire ce nombre ne supprime rien : les objets au-delà de la limite restent visibles et ne peuvent plus qu'être sortis." })

reg({ key = "slots_ultra", type = "number", default = 20, min = 1, max = CFG.MaxSlots, decimals = 0,
	label = "Emplacements des Ultra",
	help = "Le sac d'un joueur Ultra (et des superadmins). Une fin d'Ultra ne supprime rien : ce qui dépasse reste visible et ne peut plus qu'être sorti." })

reg({ key = "clear_aimed", type = "action",
	label = "Vider l'inventaire du joueur visé",
	help = "Visez le joueur avant d'ouvrir ce menu. Tout ce qu'il porte dans son sac est perdu ; son coffre de banque n'est pas touché.",
	button = "Vider", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Vider l'inventaire du joueur visé ?",
			"Tout le contenu de son sac est perdu, sans retour possible.",
			function()
				net.Start("mrp_inventory.ClearAimed")
				net.SendToServer()
			end,
			{ confirmLabel = "Vider", variant = "danger" })
	end or nil })

section("equipe", "Fouille par l'équipe",
	"L'outil « Fouille (équipe) » se donne à la prise de poste (Administration > Armes données en poste). " ..
	"Il montre le sac et les armes en main d'un joueur, et retire ce qui n'a rien à y faire : ce qui est retiré est détruit. " ..
	"Qui peut s'en servir : « Grades qui peuvent fouiller » ci-dessous (l'accès ULX mrp_inventory_fouille, le même que dans XGUI > ModernlyRP).")

reg({ key = "staff_need_duty", type = "bool", default = true,
	label = "Seulement en poste",
	help = "Coché, l'outil ne répond qu'au staff qui a pris son poste." })

reg({ key = "staff_distance", type = "number", default = 400, min = 64, max = 4000, decimals = 0,
	label = "Portée du clic gauche",
	help = "Distance à laquelle on fouille le joueur visé. Le clic droit choisit dans la liste des joueurs, sans limite de distance." })

reg({ key = "staff_notify", type = "bool", default = true,
	label = "Prévenir le joueur",
	help = "Le joueur est prévenu de chaque objet ou arme que l'équipe lui retire." })

reg({ key = "staff_open", type = "action",
	label = "Fouiller un joueur",
	help = "Le même geste que le clic droit de l'outil : choisir un joueur connecté, voir son sac et ses armes en main, retirer.",
	button = "Choisir…", icon = "search",
	onClick = CLIENT and function()
		if MRP_Inventory.Staff and MRP_Inventory.Staff.OpenChoose then MRP_Inventory.Staff.OpenChoose() end
	end or nil })









MRP_Inventory.StaffGradesNet = "mrp_inventory.StaffGrades"

if CLIENT then
	local function gradesWindow(rows)
		if IsValid(MRP_Inventory.GradesFrame) then MRP_Inventory.GradesFrame:Remove() end

		local f = vgui.Create("MRPFrame")
		f:SetTitle("Grades qui peuvent fouiller")
		f:SetSubtitle("Outil « Fouille (équipe) », accès ULX mrp_inventory_fouille")
		f:SetResponsiveSize(0.3, 0.55, 480, 420, 620, 720)
		MRP_Inventory.GradesFrame = f

		local body = vgui.Create("MRPScrollPanel", f.Body)
		body:Dock(FILL)
		body:SetItemSpacing(MRP.Space.XS)

		local note = body:Add("MRPLabel")
		note:SetRole("Small")
		note:SetColor(MRP.Color.TextMuted)
		note:SetWrap(true)
		note:SetText("Un grade hérite des droits de ceux en dessous de lui : cocher le Modérateur Test donne la fouille à tous les grades au-dessus. " ..
			"Un grade grisé l'a par héritage ; on le retire au grade qui la donne.")

		for _, r in ipairs(rows) do
			local box = body:Add("MRPCheckBox")
			local label = r.label ~= r.group and ("%s (%s)"):format(r.label, r.group) or r.group

			if r.from and r.from ~= r.group then label = label .. ", hérité de " .. r.from end

			box:SetLabel(label)
			box:SetChecked(r.from ~= nil, true)
			box:SetEnabled(r.from == nil or r.from == r.group)
			box.OnChange = function(_, on)
				net.Start(MRP_Inventory.StaffGradesNet)
					net.WriteBool(true)
					MRP.Net.WriteString(r.group, 64)
					net.WriteBool(on and true or false)
				net.SendToServer()
			end
		end

		f:Open()
	end

	net.Receive(MRP_Inventory.StaffGradesNet, function()
		local rows = MRP.Net.ReadTable(16000)

		if istable(rows) then gradesWindow(rows) end
	end)
end

reg({ key = "staff_grades", type = "action",
	label = "Grades qui peuvent fouiller",
	help = "Coche les grades ULX qui peuvent se servir de l'outil « Fouille (équipe) ». Le choix est écrit dans ULX (le même droit que dans XGUI).",
	button = "Choisir…", icon = "users", variant = "primary",
	onClick = CLIENT and function()
		net.Start(MRP_Inventory.StaffGradesNet)
			net.WriteBool(false)
		net.SendToServer()
	end or nil })

 
 
 

section("arme", "L'arme Inventaire")

reg({ key = "allow_arrested", type = "bool", default = false,
	label = "Utiliser l'inventaire menotté",
	help = "Décoché, un joueur arrêté ne peut ni ranger ni sortir quoi que ce soit. Il peut toujours être fouillé." })

reg({ key = "give_weapon", type = "bool", default = true,
	label = "Donner l'arme à l'apparition",
	help = "L'arme « Inventaire » est remise à chaque réapparition. Clic gauche range ce qui est visé, clic droit ouvre la fenêtre, {touche:+reload} fouille le joueur visé." })

reg({ key = "allow_command", type = "bool", default = true,
	label = "Ouvrir sans sortir l'arme",
	help = "Autorise la commande mrp_inventory, que le joueur peut lier à une touche. Décoché, l'arme en main est le seul accès." })

reg({ key = "weapon_viewmodel", type = "text", default = CFG.DefaultViewModel, maxlen = CFG.MaxModel,
	label = "Modèle en vue à la première personne",
	help = "Vide : on ne voit rien, et c'est le réglage par défaut. Sinon, un chemin models/… présent sur le serveur ET chez le joueur." })

reg({ key = "weapon_worldmodel", type = "text", default = CFG.DefaultWorldModel, maxlen = CFG.MaxModel,
	label = "Modèle vu par les autres",
	help = "Ce que les autres joueurs voient dans les mains du porteur. Vide : rien." })

 
 
 

section("ranger", "Ranger")

reg({ key = "allow_weapons", type = "bool", default = true,
	label = "Ranger des armes",
	help = "Les armes portées et celles qui traînent au sol, sauf celles de la liste ci-dessous." })

 
 
 
reg({ key = "weapons_refused", type = "pairlist", maxrows = CFG.MaxRules, maxkey = CFG.MaxClass, maxlen = 48,
	lowerkey = true, allowfree = true,
	default = MRP_Inventory.DefaultWeaponsRefused,
	label = "Armes qui ne se rangent pas",
	help = "Toute arme se range dans le sac, le coffre de banque et le coffre de véhicule, sauf celles-ci. S'y ajoutent d'office les outils de métier (section plus bas) et ce que le code refuse toujours (clés, téléphone, mains, physgun...). Une classe peut finir par * pour en couvrir plusieurs.",
	valuelabel = "Libellé",
	addlabel = "Ajouter une arme…",
	keylabel = "… ou saisir une classe (motif en *), puis Entrée",
	options = CLIENT and weaponOptions or nil })

 
 
reg({ key = "weapons_validate_new", type = "bool", default = true,
	label = "Armes nouvelles refusées jusqu'à validation",
	help = "Une arme arrivée avec un addon ou une mise à jour ne se range pas tant que l'équipe ne l'a pas autorisée avec le bouton ci-dessous. Décoché : elle se range tout de suite, sauf si elle est dans la liste au-dessus." })

reg({ key = "weapons_pending", type = "action",
	label = "Armes nouvelles à valider",
	help = "Les armes que personne n'a encore autorisées ni refusées. Cochez celles qui peuvent aller dans le sac ; les autres peuvent partir d'un clic dans « Armes qui ne se rangent pas ». Le staff est prévenu à sa connexion quand il y en a.",
	button = "Voir les armes", icon = "shield", variant = "primary",
	onClick = CLIENT and function() MRP_Inventory.OpenPendingWeapons() end or nil })

 
reg({ key = "weapons_validated", type = "pairlist", default = {}, hidden = true,
	maxrows = 800, maxkey = CFG.MaxClass, maxlen = 48, lowerkey = true,
	label = "Armes autorisées" })

reg({ key = "weapons_seeded", type = "bool", default = false, hidden = true,
	label = "Armes du premier démarrage autorisées" })

 
 
 
reg({ key = "jobs_no_weapons", type = "jobs", default = "police,motard,acu,swat,commandantswat,chief,legiste", maxlen = 240,
	label = "Métiers sans armes du sac",
	help = "Ces métiers ne rangent aucune arme dans leur sac et n'en sortent aucune : en service, ils n'ont que leur dotation. Leurs autres objets restent accessibles." })

reg({ key = "allow_entities", type = "bool", default = true,
	label = "Ranger des objets du monde",
	help = "Les entités visées, seulement celles de la liste ci-dessous." })

reg({ key = "entities_allowed", type = "pairlist", maxrows = CFG.MaxRules, maxkey = CFG.MaxClass, maxlen = 48,
	lowerkey = true, allowfree = true,
	default = MRP_Inventory.DefaultEntitiesAllowed,
	label = "Objets du monde qui se rangent",
	help = "Aucune entité ne se range, sauf celles-ci et celles que leur addon déclare lui-même (lingots, sachets de fentanyl, kits de tuning). La weed n'y entre jamais : elle voyage dans le sac à dos de weed. Une classe peut finir par * pour en couvrir plusieurs.",
	valuelabel = "Libellé",
	addlabel = "Ajouter un objet…",
	keylabel = "… ou saisir une classe (motif en *), puis Entrée",
	options = CLIENT and entityOptions or nil })

reg({ key = "store_distance", type = "number", default = 96, min = 32, max = 256, decimals = 0,
	label = "Portée de ramassage",
	help = "Distance maximale entre le joueur et ce qu'il range, en unités de jeu." })

reg({ key = "store_delay", type = "number", default = 0.6, min = 0, max = 10, decimals = 1,
	label = "Délai entre deux rangements",
	help = "Secondes. Protège des clics répétés autant que du serveur." })

reg({ key = "keep_clip", type = "bool", default = true,
	label = "Conserver le chargeur d'une arme",
	help = "Les munitions du chargeur reviennent avec l'arme. La réserve de munitions, elle, n'est jamais touchée : c'est une quantité partagée, donc un risque de duplication." })

reg({ key = "respect_ownership", type = "bool", default = true,
	label = "Respecter la propriété",
	help = "Refuse de ranger une entité qui appartient à quelqu'un d'autre (DarkRP ou un module de protection de props)." })

 
 
 
reg({ key = "free_take", type = "pairlist", maxrows = 64, maxkey = CFG.MaxClass, maxlen = 48,
	lowerkey = true, allowfree = true,
	default = {
		{ key = "zgo2_jar*",              value = "Bocaux de weed" },
		{ key = "zgo2_baggy",             value = "Pochons de weed" },
		{ key = "zgo2_weedblock",         value = "Blocs d'herbe" },
		{ key = "zgo2_weedbranch",        value = "Branches de weed" },
		{ key = "zgo2_joint_ent",         value = "Joints" },
		{ key = "zgo2_edible",            value = "Gâteaux à la weed" },
		{ key = "zmlab2_item_meth",       value = "Sachets de meth" },
		{ key = "mrp_fentanyl_powder",    value = "Bocaux de fentanyl" },
		{ key = "mrp_fentanyl_pills",     value = "Sachets de cachets" },
		{ key = "mrp_fentanyl_paste",     value = "Pâte de fentanyl" },
		{ key = "mrp_fentanyl_drytray",   value = "Poudre de fentanyl à sécher" },
		{ key = "drug",                   value = "Drogue" },
	},
	label = "Objets que tout le monde peut prendre",
	help = "Posés au sol, ces objets se prennent par n'importe qui (main, gravity gun, sac, coffre de véhicule) : la drogue se vole. Tout le reste ne se prend que par son propriétaire. Une classe peut finir par * pour en couvrir plusieurs.",
	valuelabel = "Libellé",
	addlabel = "Ajouter un objet…",
	keylabel = "… ou saisir une classe (motif en *), puis Entrée",
	options = CLIENT and entityOptions or nil })

reg({ key = "block_constrained", type = "bool", default = true,
	label = "Refuser ce qui est attaché",
	help = "Une entité soudée, contrainte ou parentée ne se range pas : c'est le moyen le plus simple de faire disparaître une barricade." })

reg({ key = "max_mass", type = "number", default = 0, min = 0, max = 1000, decimals = 0,
	label = "Masse maximale d'un objet",
	help = "En kilos, 0 pour ne pas limiter. Empêche de glisser une porte blindée dans une poche." })

 
 
 

section("outils", "Outils de métier",
	"Ce qu'un métier remet (hache, canne, pioche, fusil de chasse...) ne se range jamais : il revient à chaque prise de poste et part avec le métier.")

reg({ key = "job_tools_list", type = "action",
	label = "Outils de métier reconnus",
	help = "Trouvés seuls : les armes de chaque métier, les outils faits sur la base commune des outils, ceux que les addons de métier déclarent, et la liste ci-dessous. Une arme vendue par une boutique n'en fait jamais partie. Cliquer sur un outil propose de l'exclure.",
	button = "Voir la liste", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() MRP_Inventory.OpenJobTools() end or nil })

reg({ key = "job_tools_extra", type = "pairlist", default = {},
	maxrows = 64, maxkey = CFG.MaxClass, maxlen = 48, lowerkey = true, allowfree = true,
	label = "Outils de métier en plus",
	help = "Une arme qu'un métier remet mais que la détection ne voit pas. Le texte est le métier qui la donne, pour s'y retrouver.",
	valuelabel = "Métier",
	addlabel = "Ajouter une arme…",
	keylabel = "… ou saisir une classe, puis Entrée",
	options = CLIENT and weaponOptions or nil })

reg({ key = "job_tools_except", type = "pairlist", default = {},
	maxrows = 64, maxkey = CFG.MaxClass, maxlen = 48, lowerkey = true, allowfree = true,
	label = "Jamais des outils de métier",
	help = "Une arme trouvée à tort comme outil de métier : elle se range de nouveau. L'exemplaire remis par un métier reste refusé.",
	valuelabel = "Pourquoi",
	addlabel = "Ajouter une arme…",
	keylabel = "… ou saisir une classe, puis Entrée",
	options = CLIENT and weaponOptions or nil })

reg({ key = "job_tools_purge", type = "action",
	label = "Retirer ce qui ne se range plus",
	help = "Sacs, coffres de banque et coffres de véhicule, joueurs absents compris : tout objet que les règles refusent aujourd'hui (outils de métier, armes de la liste, weed, objets retirés de la liste). Les lignes retirées sont gardées dans data/mrp_sauvegardes. Au démarrage, le serveur retire seul les outils de métier, rien d'autre.",
	button = "Retirer", icon = "trash", variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Retirer ce qui ne se range plus ?",
			"Ces objets disparaissent des sacs et des coffres, joueurs absents compris. Une copie est gardée sur le serveur.",
			function()
				net.Start("mrp_inventory.PurgeJobTools")
				net.SendToServer()
			end,
			{ confirmLabel = "Retirer", variant = "danger" })
	end or nil })

 
 
 

section("sortir", "Sortir")

reg({ key = "drop_delay", type = "number", default = 0.4, min = 0, max = 10, decimals = 1,
	label = "Délai entre deux sorties",
	help = "Secondes. Évite qu'un inventaire entier se vide en une frame." })

reg({ key = "drop_owner", type = "bool", default = true,
	label = "Rendre la propriété en sortant",
	help = "L'objet posé au sol appartient au joueur qui l'a sorti." })

 
 
 

section("mort", "À la mort")

 
 
reg({ key = "death_mode", type = "choice", default = "keep",
	choices = {
		{ value = "keep",  label = "Tout conserver" },
		{ value = "drop",  label = "Tout tomber au sol" },
		{ value = "clear", label = "Tout perdre" },
	},
	label = "À la mort",
	help = "Ce que devient le contenu de l'inventaire quand le joueur meurt." })

reg({ key = "death_drop_max", type = "number", default = 8, min = 0, max = CFG.MaxSlots, decimals = 0,
	label = "Objets tombés au maximum",
	help = "Au-delà, le reste est perdu plutôt que posé : douze caisses qui apparaissent d'un coup font tomber le serveur, pas l'ambiance." })

 
 
 
 
 
 
 

section("banque", "Banque")

reg({ key = "bank_enabled", type = "bool", default = true,
	label = "Activer la banque",
	help = "Les coffres posés sur la map n'ouvrent plus rien si c'est décoché. Leur contenu reste en base." })

reg({ key = "bank_slots", type = "number", default = 32, min = 1, max = CFG.MaxBankSlots, decimals = 0,
	label = "Emplacements du coffre",
	help = "Le coffre d'un joueur est le même sur tous les coffres de la carte : c'est un compte, pas une caisse. Réduire ce nombre ne supprime rien : les objets au-delà de la limite ne peuvent plus qu'être retirés." })

reg({ key = "bank_distance", type = "number", default = 120, min = 48, max = 300, decimals = 0,
	label = "Portée du coffre",
	help = "Le joueur qui s'éloigne au-delà voit sa fenêtre se fermer. Mesurée depuis le coffre." })

reg({ key = "bank_delay", type = "number", default = 0.25, min = 0, max = 10, decimals = 2,
	label = "Délai entre deux mouvements",
	help = "Secondes entre deux dépôts ou retraits. Protège des clics répétés autant que du serveur." })

reg({ key = "bank_jobs", type = "jobs", default = "", maxlen = 240,
	label = "Métiers autorisés au coffre",
	help = "Vide : tout le monde y a accès." })

 
 
reg({ key = "bank_title", type = "text", default = CFG.BankTitle, maxlen = CFG.MaxName,
	hidden = true,
	label = "Enseigne des coffres",
	help = "Le texte affiché au-dessus des coffres qui n'ont pas d'enseigne à eux." })

reg({ key = "bank_model", type = "text", default = CFG.BankModel, maxlen = CFG.MaxModel,
	label = "Modèle des coffres",
	help = "Chemin models/… présent sur le serveur. Ne change que les coffres posés ensuite " ..
		"(l'éditeur de pose ne change pas le modèle d'un coffre : c'est un meuble, pas un PNJ)." })

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

section("vehicule", "Coffre de véhicule")

reg({ key = "trunk_enabled", type = "bool", default = true,
	label = "Activer le coffre de véhicule",
	help = "Décoché, l'arrière des véhicules n'ouvre plus rien. Ce qui y était rangé est traité comme si le véhicule disparaissait." })

reg({ key = "trunk_slots", type = "number", default = 6, min = 1, max = CFG.MaxTrunkSlots, decimals = 0,
	label = "Emplacements du plus grand véhicule",
	help = "Le coffre d'un véhicule se calcule d'après sa taille : celui qui atteint le volume de référence a ce nombre d'emplacements, les autres en proportion (1 au moins). Un véhicule se règle aussi à part, en le visant." })

reg({ key = "trunk_ref_volume", type = "number", default = 2190, min = 100, max = 20000, decimals = 0,
	label = "Volume de référence",
	help = "En milliers d'unités cubes (boîte de collision). Le Ford F-250 mesure 2190 : c'est le plus grand véhicule à coffre vendu aux joueurs. Motos et véhicules de métier n'ont pas de coffre, sauf la dotation d'un véhicule de service." })

reg({ key = "trunk_distance", type = "number", default = 110, min = 48, max = 250, decimals = 0,
	label = "Portée du coffre",
	help = "Le joueur qui s'éloigne au-delà voit sa fenêtre se fermer. Mesurée depuis le véhicule." })

reg({ key = "trunk_zone", type = "number", default = 0.35, min = 0.1, max = 0.6, decimals = 2,
	label = "Profondeur de la zone arrière",
	help = "Part de la longueur du véhicule, depuis l'arrière, où le E ouvre le coffre au lieu de faire monter. 0,35 = le tiers arrière. Trop grand, on n'entre plus par les portes arrière." })

reg({ key = "trunk_max_speed", type = "number", default = 3, min = 1, max = 30, decimals = 0,
	label = "Vitesse au-delà de laquelle le coffre se ferme",
	help = "En km/h. Un véhicule qui roule plus vite garde son coffre fermé, pour tout le monde et même déverrouillé : on ne vide pas une voiture qui passe. Une fenêtre déjà ouverte se ferme dès que le véhicule démarre." })

reg({ key = "trunk_access", type = "choice", default = "unlocked",
	choices = {
		{ value = "owner",    label = "Le propriétaire, véhicule déverrouillé" },
		{ value = "unlocked", label = "Tout le monde, véhicule déverrouillé" },
		{ value = "all",      label = "Tout le monde, verrou ignoré" },
	},
	label = "Qui ouvre le coffre",
	help = "Le verrou passe avant la propriété : une voiture fermée garde son coffre fermé, y compris pour son propriétaire ; il lui suffit de la déverrouiller. C'est ce qui donne sa valeur au crochetage. Seul « tout le monde » ignore le verrou." })

reg({ key = "trunk_delay", type = "number", default = 0.25, min = 0, max = 10, decimals = 2,
	label = "Délai entre deux mouvements",
	help = "Secondes entre deux dépôts ou retraits. Protège des clics répétés autant que du serveur." })

 
 
 
reg({ key = "trunk_removed", type = "choice", default = "clear",
	choices = {
		{ value = "drop",  label = "Tomber au sol" },
		{ value = "clear", label = "Être perdu" },
	},
	label = "Quand le véhicule disparaît",
	help = "Un véhicule détruit, retiré ou parti avec son propriétaire emmène son coffre, objets chargés depuis le sol compris. Le contenu ne se garde nulle part. Le concessionnaire refuse de ranger un véhicule dont le coffre n'est pas vide." })

reg({ key = "trunk_owner_change", type = "choice", default = "drop",
	choices = {
		{ value = "keep",  label = "Rester dans le véhicule" },
		{ value = "drop",  label = "Tomber au sol" },
		{ value = "clear", label = "Être perdu" },
	},
	label = "Quand le véhicule change de mains",
	help = "Une voiture vendue, rendue ou reprise garde son coffre : sans cette règle, l'acheteur suivant hérite de ce que le précédent y avait laissé. « Rester dans le véhicule » est le choix de ceux qui veulent qu'un coffre se vende avec la voiture." })

reg({ key = "trunk_drop_max", type = "number", default = 8, min = 0, max = CFG.MaxTrunkSlots, decimals = 0,
	label = "Objets tombés au maximum",
	help = "Au-delà, le reste est perdu plutôt que posé : douze caisses qui apparaissent d'un coup font tomber le serveur." })

reg({ key = "trunk_sound", type = "bool", default = true,
	label = "Bruit du hayon",
	help = "Le coffre qui s'ouvre et se referme s'entend autour du véhicule, pas seulement par celui qui l'ouvre. Décoché, tout se fait en silence." })

reg({ key = "trunk_set", type = "action",
	label = "Régler le coffre du véhicule visé",
	help = "Le nombre d'emplacements est retenu pour ce MODÈLE de véhicule, donc pour tous ses exemplaires. Visez avant d'ouvrir ce menu.",
	button = "Régler", icon = "edit", variant = "primary",
	onClick = CLIENT and function() MRP_Inventory.PromptTrunkSlots() end or nil })

reg({ key = "trunk_loadout", type = "action",
	label = "Dotations des véhicules de service",
	help = "Ce que chaque véhicule de service a déjà dans son coffre (herse, mégaphone, extincteur...) : on coche le matériel, puis les métiers et le grade minimal qui peuvent le prendre en main. Les véhicules des concessions de service sont listés d'office. Posée une seule fois par sortie : vider le coffre ne la reconstitue pas, et un changement vaut à la prochaine sortie du véhicule.",
	button = "Ouvrir les dotations", icon = "shield", variant = "primary",
	onClick = CLIENT and function()
		net.Start("mrp_inventory.LoadoutOpen")
		net.SendToServer()
	end or nil })

reg({ key = "trunk_rules", type = "action",
	label = "Véhicules réglés à part",
	help = "La liste des modèles qui ont leur propre nombre d'emplacements, avec de quoi les oublier.",
	button = "Ouvrir la liste", icon = "menu", variant = "secondary",
	onClick = CLIENT and function() MRP_Inventory.OpenTrunkRules() end or nil })

 
 
 

 
 
 
 

 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_inventory", key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function int(key, fallback, min, max)
	return math.floor(num(key, fallback, min, max))
end

function MRP_Inventory.Enabled()       return setting("enabled", true) == true end
 
 
 
function MRP_Inventory.Slots(ply)
	local base = int("slots", 12, 1, CFG.MaxSlots)

	if IsValid(ply) and MRP.HasUltraAccess(ply) then
		return math.max(base, int("slots_ultra", 20, 1, CFG.MaxSlots))
	end

	return base
end

function MRP_Inventory.AllowArrested() return setting("allow_arrested", false) == true end
function MRP_Inventory.GiveWeapon()    return setting("give_weapon", true) == true end
function MRP_Inventory.AllowCommand()  return setting("allow_command", true) == true end
function MRP_Inventory.ViewModel()     return MRP_Inventory.CleanModel(setting("weapon_viewmodel", CFG.DefaultViewModel), true) end
function MRP_Inventory.WorldModel()    return MRP_Inventory.CleanModel(setting("weapon_worldmodel", CFG.DefaultWorldModel), true) end

function MRP_Inventory.AllowWeapons()  return setting("allow_weapons", true) == true end
function MRP_Inventory.AllowEntities() return setting("allow_entities", true) == true end
function MRP_Inventory.StoreDistance() return num("store_distance", 96, 32, 256) end
function MRP_Inventory.StoreDelay()    return num("store_delay", 0.6, 0, 10) end
function MRP_Inventory.KeepClip()      return setting("keep_clip", true) == true end
function MRP_Inventory.RespectOwner()  return setting("respect_ownership", true) == true end
function MRP_Inventory.BlockConstrained() return setting("block_constrained", true) == true end
function MRP_Inventory.MaxMass()       return num("max_mass", 0, 0, 1000) end

function MRP_Inventory.DropDelay()     return num("drop_delay", 0.4, 0, 10) end
function MRP_Inventory.DropOwner()     return setting("drop_owner", true) == true end

function MRP_Inventory.DeathMode()
	local mode = setting("death_mode", "keep")

	if mode ~= "keep" and mode ~= "drop" and mode ~= "clear" then return "keep" end

	return mode
end

function MRP_Inventory.DeathDropMax()  return int("death_drop_max", 8, 0, CFG.MaxSlots) end

function MRP_Inventory.BankEnabled()   return setting("bank_enabled", true) == true end
function MRP_Inventory.BankSlots()     return int("bank_slots", 32, 1, CFG.MaxBankSlots) end
function MRP_Inventory.BankDistance()  return num("bank_distance", 120, 48, 300) end
function MRP_Inventory.BankDelay()     return num("bank_delay", 0.25, 0, 10) end
function MRP_Inventory.BankTitle()
	local title = MRP_Inventory.CleanText(setting("bank_title", CFG.BankTitle), CFG.MaxName)

	return title ~= "" and title or CFG.BankTitle
end

function MRP_Inventory.BankModel()
	local model = MRP_Inventory.CleanModel(setting("bank_model", CFG.BankModel))

	 
	 
	if model == CFG.FallbackModel then model = CFG.BankModel end

	 
	if SERVER and not file.Exists(model, "GAME") then return CFG.BankModelSecours or model end

	return model
end

function MRP_Inventory.TrunkEnabled()   return setting("trunk_enabled", true) == true end
function MRP_Inventory.TrunkDefaultSlots() return int("trunk_slots", 6, 1, CFG.MaxTrunkSlots) end
function MRP_Inventory.TrunkRefVolume()  return num("trunk_ref_volume", 2190, 100, 20000) * 1000 end
function MRP_Inventory.TrunkDistance()  return num("trunk_distance", 110, 48, 250) end
function MRP_Inventory.TrunkZone()      return num("trunk_zone", 0.35, 0.1, 0.6) end
function MRP_Inventory.TrunkMaxSpeed() return num("trunk_max_speed", 3, 1, 30) end
function MRP_Inventory.TrunkDelay()     return num("trunk_delay", 0.25, 0, 10) end
function MRP_Inventory.TrunkDropMax()   return int("trunk_drop_max", 8, 0, CFG.MaxTrunkSlots) end

function MRP_Inventory.TrunkOwnerChange()
	local mode = setting("trunk_owner_change", "drop")

	if mode ~= "keep" and mode ~= "drop" and mode ~= "clear" then return "keep" end

	return mode
end
function MRP_Inventory.TrunkSound()     return setting("trunk_sound", true) == true end

function MRP_Inventory.TrunkAccess()
	local mode = setting("trunk_access", "unlocked")

	if mode ~= "owner" and mode ~= "unlocked" and mode ~= "all" then return "unlocked" end

	return mode
end

function MRP_Inventory.TrunkRemoved()
	local mode = setting("trunk_removed", "clear")

	if mode ~= "drop" and mode ~= "clear" then return "clear" end

	return mode
end

 
 
 
 
function MRP_Inventory.TrunkRules()
	local rules = MRP.Sync and MRP.Sync.Get(MRP_Inventory.TrunkSyncKey)

	return istable(rules) and rules or {}
end

 
 
 
 
 
 
 
 
function MRP_Inventory.JobVehicle(ent)
	return IsValid(ent) and (ent:GetNW2Bool("MRPService", false) or ent:GetNW2Bool("MRPJobVehicle", false))
end

 
 
 
 
function MRP_Inventory.TrunkPersonal(ent)
	return not MRP_Inventory.JobVehicle(ent)
end

 
 
local volumeCache = {}

local function volumeOf(ent)
	local model = ent:GetModel() or ""
	local hit = volumeCache[model]

	if hit then return hit end

	local d = ent:OBBMaxs() - ent:OBBMins()
	local v = math.abs(d.x * d.y * d.z)

	 
	if v > 1000 then volumeCache[model] = v end

	return v
end

 
local function isBike(ent)
	return ent.IsGlideVehicle and Glide and Glide.VEHICLE_TYPE
		and ent.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE
end

 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkSlots(ent)
	if not IsValid(ent) then return MRP_Inventory.TrunkDefaultSlots() end

	if MRP_Inventory.JobVehicle(ent) then
		local rule = MRP_Inventory.LoadoutFor and MRP_Inventory.LoadoutFor(ent)
		local n = istable(rule) and istable(rule.items) and #rule.items or 0

		return math.Clamp(n, 0, CFG.MaxTrunkSlots)
	end

	local rules = MRP_Inventory.TrunkRules()

	 
	 
	 
	local function slotsOf(rule)
		if isnumber(rule) then return rule end
		if istable(rule) and isnumber(rule.slots) then return rule.slots end

		return nil
	end

	local byModel = slotsOf(rules[string.lower(ent:GetModel() or "")])

	if byModel then return math.Clamp(math.floor(byModel), 0, CFG.MaxTrunkSlots) end

	local byClass = slotsOf(rules[string.lower(ent:GetClass() or "")])

	if byClass then return math.Clamp(math.floor(byClass), 0, CFG.MaxTrunkSlots) end

	if isBike(ent) then return 0 end

	local max = MRP_Inventory.TrunkDefaultSlots()

	return math.Clamp(math.Round(max * volumeOf(ent) / MRP_Inventory.TrunkRefVolume()), 1, max)
end

function MRP_Inventory.SearchEnabled()  return false end  
function MRP_Inventory.SearchDistance() return num("search_distance", 96, 48, 256) end
function MRP_Inventory.SearchTime()     return num("search_time", 3, 0, 30) end
function MRP_Inventory.SearchArrested() return setting("search_require_arrested", true) == true end
function MRP_Inventory.SearchAllowDead() return setting("search_allow_dead", true) == true end
function MRP_Inventory.SearchCanTake()  return setting("search_can_take", true) == true end
function MRP_Inventory.SearchNotify()   return setting("search_notify", true) == true end
function MRP_Inventory.SearchCooldown() return num("search_cooldown", 5, 0, 300) end

function MRP_Inventory.StaffNeedDuty() return setting("staff_need_duty", true) == true end
function MRP_Inventory.StaffDistance() return num("staff_distance", 400, 64, 4000) end
function MRP_Inventory.StaffNotify()   return setting("staff_notify", true) == true end

 
 
 
function MRP_Inventory.SearchJobs()
	local raw = setting("search_jobs", "")

	if not isstring(raw) or string.Trim(raw) == "" then return {} end

	local out = {}

	for _, piece in ipairs(string.Explode(",", raw)) do
		local cmd = string.lower(string.Trim(piece))

		if cmd ~= "" then out[cmd] = true end
	end

	return out
end

 
 
function MRP_Inventory.NoWeapons(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end

	local raw = setting("jobs_no_weapons", "police,motard,acu,swat,commandantswat,chief,legiste")
	if not isstring(raw) or string.Trim(raw) == "" then return false end

	local job = ply:getJobTable()
	local command = job and string.lower(job.command or "") or ""
	if command == "" then return false end

	for _, piece in ipairs(string.Explode(",", raw)) do
		if string.lower(string.Trim(piece)) == command then return true end
	end

	return false
end

 
function MRP_Inventory.IsWeaponItem(kind, class)
	return kind == "weapon" or class == "spawned_weapon" or class == "spawned_shipment"
end

 
 
function MRP_Inventory.JobCanBank(ply)
	if not IsValid(ply) then return false end

	local raw = setting("bank_jobs", "")

	if not isstring(raw) or string.Trim(raw) == "" then return true end

	if not ply.getJobTable then return false end

	local job = ply:getJobTable()
	local command = job and string.lower(job.command or "") or ""

	for _, piece in ipairs(string.Explode(",", raw)) do
		if string.lower(string.Trim(piece)) == command and command ~= "" then return true end
	end

	return false
end

 
 
function MRP_Inventory.JobCanSearch(ply)
	if not IsValid(ply) then return false end

	local jobs = MRP_Inventory.SearchJobs()

	if not next(jobs) then return true end

	if not ply.getJobTable then return false end

	local job = ply:getJobTable()

	return job ~= nil and jobs[string.lower(job.command or "")] == true
end


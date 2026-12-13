-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/sh_settings.lua









local E = MRP_Eboueur
local ID = E.ID

MRP.Settings.Addon(ID, "Éboueur", "Tournée en camion-poubelle, sacs, vidage, objets perdus", "trash")
MRP.RegisterPrivilege(E.Privilege, "superadmin", "Gérer le métier d'éboueur (dépôt, conteneurs, points de vidage)")

 
 
local R = MRP.Settings.Reader(ID)

local function reg(def) MRP.Settings.Register(ID, def) end
local function section(key, title, help) if MRP.Settings.Section then MRP.Settings.Section(ID, key, title, help) end end

local function num(key, default, min, max, label, help, decimals)
	reg({ key = key, type = "number", default = default, min = min, max = max, decimals = decimals, label = label, help = help })
end

local function text(key, default, maxlen, label, help)
	reg({ key = key, type = "text", default = default, maxlen = maxlen, label = label, help = help })
end

if MRP.Settings.PoseButton then
	MRP.Settings.PoseButton(ID, "Le chef de dépôt, la sortie du camion, le point de vidage et les conteneurs se posent dans l'éditeur de pose ({touche:@mrp_pose}).")
end

 
 
 

reg({
	key = "enabled", type = "bool", default = true,
	label = "Éboueur actif",
	help = "Coupé : le chef de dépôt ne sort plus de camion, les conteneurs ne se remplissent plus, la benne ne se vide plus.",
})

reg({
	key = "remise", type = "action",
	label = "Remettre la ville en ordre",
	help = "Range tous les camions de la société, retire les sacs qui traînent et remplit les conteneurs à moitié.",
	button = "Tout ranger", icon = "refresh",
	onClick = CLIENT and function()
		net.Start(E.Net.staff)
		net.WriteString("remise")
		net.SendToServer()
	end or nil,
})

 
 
 

section("camion", "Camion-poubelle", "Le véhicule que le chef de dépôt sort, et sa trémie.")

local CAMION = "td2_truck01_garbage_glide"
reg({ key = "truck_class", type = "classes", kind = "vehicle", single = true, default = CAMION, label = "Camion",
	help = 
	"Un véhicule Glide installé sur le serveur. Par défaut le camion-poubelle (Rockford - Services). Pour un autre camion, recaler la zone ci-dessous ; une benne ouverte (td_truck7_tipper_glide) : profondeur 55, bas 40, haut 146."})
num("truck_cooldown", 30, 0, 600, "Délai avant de ressortir un camion (s)")
num("truck_return", 600, 60, 3600, "Rangé tout seul après (s) sans éboueur à moins de 30 m",
	"Un camion abandonné rentre au dépôt, benne perdue.")
num("benne_cap", 20, 4, 200, "Capacité de la benne, sans amélioration (sacs)")
num("benne_avant", 16, 5, 100, "Benne : profondeur depuis l'arrière (% de la longueur du camion)",
	"La zone où un sac lancé compte, mesurée sur la boîte du véhicule. Camion-poubelle : la trémie arrière.")
num("benne_bas", 32, 0, 100, "Benne : bas de la zone (% de la hauteur du camion)")
num("benne_haut", 92, 10, 200, "Benne : haut de la zone (% de la hauteur du camion)",
	"Au-dessus de 100 : la zone dépasse le toit (benne ouverte).")
num("benne_marge", 12, 0, 80, "Benne : marge autour de la zone (unités)", "Plus grande : plus facile.")
num("compresse_tous", 6, 2, 50, "La benne compresse tous les (sacs)", "Effet seulement.")
num("equipe_max", 2, 1, 4, "Éboueurs par camion au plus")

 
 
 

section("sacs", "Sacs et lancer", "Les conteneurs, le lancer et le combo.")

num("conteneur_max", 4, 1, 20, "Sacs par conteneur au plus")
num("conteneur_regen", 90, 10, 1800, "Un sac de plus dans un conteneur toutes les (s)")
num("lancer_min", 260, 50, 1500, "Lancer : vitesse à vide (u/s)")
num("lancer_max", 760, 100, 2500, "Lancer : vitesse à pleine charge (u/s)")
num("lancer_monte", 160, 0, 800, "Lancer : élan vers le haut (u/s)")
num("lancer_charge", 1.1, 0.3, 4, "Lancer : temps pour charger à fond (s)",
	"Clic tenu, la jauge monte puis redescend : il faut relâcher au bon moment.", 1)
num("sac_vie", 120, 10, 900, "Un sac raté reste au sol (s)", "Il se ramasse à la touche d'usage, puis disparaît.")
num("combo_fenetre", 12, 2, 60, "Combo : délai entre deux paniers (s)")
num("combo_pas", 10, 0, 100, "Combo : bonus par panier d'affilée (%)")
num("combo_max", 60, 0, 300, "Combo : bonus au plus (%)")

 
 
 

section("paie", "Tournée et paie", "Tout se paie au vidage, au dépôt.")

num("prix_sac", 60, 0, 2000, "Paie par sac vidé ($)")
num("tournee_par", 4, 1, 50, "Tournée : un conteneur pour (sacs de capacité)",
	"Benne de 20 et 4 : tournée de 5 conteneurs. Une benne plus grande fait une tournée plus longue.")
num("tournee_min", 3, 1, 30, "Tournée : conteneurs au moins")
num("tournee_sacs", 2, 1, 20, "Tournée : sacs à prendre par conteneur pour le valider")
num("tournee_bonus", 80, 0, 5000, "Tournée bouclée : prime par conteneur ($)")
num("duo_bonus", 15, 0, 100, "À deux : bonus sur la part de chacun (%)",
	"La benne se partage entre les éboueurs qui y ont lancé, chacun touche sa part plus ce bonus.")
num("vidage_rayon", 450, 100, 3000, "Vidage : rayon autour du point (unités)")
num("vidage_portee", 320, 100, 1000, "Vidage : distance au camion (unités)")
num("xp_vidage", 25, 0, 1000, "XP par benne vidée")
num("xp_sac", 1, 0, 100, "XP par sac vidé")

 
 
 

section("objets", "Objets perdus", "Un sac sur tant brille : il cache un objet du carnet.")

num("brille_chance", 4, 0, 100, "Chance qu'un nouveau sac brille (%)", nil, 1)
 
 
 

 
 
 

section("cachette", "Se cacher dans un conteneur", "Tout joueur peut plonger dans un conteneur pour s'y cacher (touche d'usage ; Marcher + usage pour un éboueur). Saut pour ressortir.")

reg({
	key = "cachette", type = "bool", default = true,
	label = "Cachette active",
	help = "Coupée : la touche d'usage sur un conteneur ne fait plus plonger personne.",
})
reg({
	key = "cachette_fouille", type = "bool", default = true,
	label = "On peut débusquer celui qui s'y cache",
	help = "Un autre joueur qui ouvre le conteneur (touche d'usage) en fait sortir celui qui s'y cache.",
})
num("cachette_delai", 3, 0, 60, "Délai entre deux cachettes (s)")
num("cachette_max", 120, 0, 1800, "Temps maximum caché (s)",
	"Au bout de ce temps, le joueur ressort tout seul. 0 : sans limite.")
num("cachette_meme", 120, 0, 3600, "Délai avant de retourner dans la même benne (s)",
	"Après en être sorti (de lui-même, débusqué ou au bout du temps maximum), il doit en trouver une autre. 0 : aucun délai.")
num("cachette_vie", 150, 0, 5000, "Solidité d'une benne occupée (dégâts)",
	"Coups et tirs sur une benne où quelqu'un se cache : à ce total, il est éjecté. La benne n'est jamais abîmée, les dégâts ne passent pas au joueur caché, et une benne vide ne compte rien. 0 : impossible de le forcer.")

 
 
 

function E.Num(key) return R.Num(key) end

function E.Int(key) return R.Int(key) end

function E.Text(key) return R.Text(key) end

function E.Bool(key) return R.Bool(key, true) end

function E.Enabled() return R.Bool("enabled", true) end

 
 
 
 
 
 
 
 

E.Metier = "eboueur"

 
local PRIX = { 150, 350, 800, 2500 }
local GOLD = { 0, 0, 0.01, 0.03 }

function E.DeclareMetiers()
	local M = MRP.Metiers
	if not (M and M.Collection and M.Amelioration) then return false end

	local objets = {}
	for _, o in ipairs(E.Collection) do
		objets[#objets + 1] = {
			id = o.id, nom = o.nom, rarete = o.rarete, description = o.desc,
			modele = util.IsValidModel(o.modele) and o.modele or nil, icone = o.icone,
			prix = PRIX[o.rarete], gold = GOLD[o.rarete],
		}
	end
	M.Collection(E.Metier, { titre = "Objets perdus", couverture = "cuir", onglet = ID, objets = objets })

	M.Amelioration(E.Metier, { id = "benne", nom = "Benne", icone = "trash",
		description = "Une benne plus grande : plus de sacs entre deux vidages, et des tournées plus longues. Valeur : capacité en sacs.",
		niveaux = { { prix = 12000, valeur = 28 }, { prix = 30000, valeur = 36 }, { prix = 60000, valeur = 48 } } })

	M.Amelioration(E.Metier, { id = "gants", nom = "Gants renforcés", icone = "fist",
		description = "Porter plusieurs sacs à la fois. Valeur : sacs portés.",
		niveaux = { { prix = 8000, valeur = 2 }, { prix = 25000, valeur = 3 } } })

	 
	 
	 
	if M.Bureau then
		M.Bureau(E.Metier, {
			titre = "Éboueur", icone = "trash", sousTitre = "Service de ramassage de Rockford",
			equipe = function(ply) return E.IsEboueur(ply) end,
		})
	end

	E.MetiersDeclared = true
	return true
end

 
 
hook.Add("Initialize", "MRP_Eboueur.Metiers", function() E.DeclareMetiers() end)
if MRP.Metiers then E.DeclareMetiers() end

 
 
 
 
 
 
 
 

local function myTruck()
	local t = LocalPlayer():GetNW2Entity(E.NW.monCamion)
	return IsValid(t) and t or nil
end

local function registerChef()
	if not (MRP.Vendor and isfunction(MRP.Vendor.Register)) then return end

	MRP.Vendor.Register(E.VendorType, {
		label = "Chef de dépôt (éboueurs)",
		icon = "trash",
		defaultTitle = "Chef de dépôt",
		model = E.Model("chef"),
		models = { E.Model("chef"), E.Model("chef_f") },
		tab = E.ID,
		robbable = false,
		dress = true,

		onOpen = SERVER and function(ply, npc) E.ChefDemande(ply, npc) end or nil,

		describe = CLIENT and function(plate)
			if not E.IsEboueur(LocalPlayer()) then
				plate.subtitle = "Service de ramassage de Rockford"
				return
			end
			local t, key = myTruck(), MRP.Keys.Bind("+use")
			if t then
				plate.subtitle = ("%s : ranger le camion (benne %d / %d)"):format(key, t:GetNW2Int(E.NW.benne, 0), t:GetNW2Int(E.NW.cap, 0))
			else
				plate.subtitle = ("%s : sortir le camion"):format(key)
			end
		end or nil,
	})

	 
	if MRP.PNJ and MRP.PNJ.ParVendeur then MRP.PNJ.ParVendeur[E.VendorType] = "detendu" end
end

registerChef()
hook.Add("MRP.VendorLoaded", "MRP_Eboueur.Chef", registerChef)


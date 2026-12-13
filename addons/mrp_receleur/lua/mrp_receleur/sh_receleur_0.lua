-- oink.industries
-- lua source: addons/mrp_receleur/lua/mrp_receleur/sh_receleur.lua











































MRP = MRP or {}
MRP.Receleur = MRP.Receleur or {}

local Rc = MRP.Receleur

Rc.TYPE = "receleur"
Rc.ADDON = "mrp_receleur"
 
 
 
 
function Rc.MarcheNoir()
	if MRP_GunShop and MRP_GunShop.UndergroundShop then return MRP_GunShop.UndergroundShop() end

	return "marche_noir"
end

Rc.Objets = Rc.Objets or {}

local O = Rc.Objets














Rc.Affaires = Rc.Affaires or {}

Rc.Rayons = {
	{ key = "materiel", label = "Matériel" },
}

 
 
 

local function objet(key, def)
	O[key] = O[key] or {}
	for k, v in pairs(def) do O[key][k] = v end
end

 
 
 
objet("crochet", {
	label = "Crochet",
	desc = "Pour les serrures des portes et des voitures. Il faut s'y reprendre, et ça se remarque.",
	icon = "key", rayon = "materiel", class = "dsr_lockpick",
	defaut = { prix = 6000, braqueur = true },
})

 
 
 
 
objet("pied_de_biche", {
	label = "Pied-de-biche",
	desc = "Pour forcer ce qui est fermé, comme un fourgon abandonné. En main, maintenez la touche d'usage dessus.",
	icon = "tool", rayon = "materiel", class = "tfa_nmrih_crowbar",
	defaut = { prix = 1500, braqueur = true },
})

 
 
 
 
 
objet("sac_weed", {
	label = "Sac à dos de weed",
	desc = "Pour transporter bocaux, blocs, sachets, joints et graines. Clic gauche pour ranger ce que vous visez, clic droit pour l'ouvrir. À votre mort, il tombe avec tout ce qu'il contient.",
	icon = "bag", rayon = "materiel", class = "zgo2_backpack",
	defaut = { prix = 2500 },
})

 
 
 
Rc.Usine = {
	{ key = "heist_drill", prix = 12000, braqueur = true },
	{ key = "heist_bag", prix = 500, braqueur = true },
	{ key = "heist_hackkit", prix = 8000, braqueur = true },
	{ key = "heist_cracker", prix = 6000, braqueur = true },
	{ key = "heist_guide", prix = 500, braqueur = true },
	{ key = "jewelry_cutter", prix = 4000, braqueur = true },
	{ key = "jewelry_crowbar", prix = 900, braqueur = true },
	{ key = "crochet", prix = 6000, braqueur = true },
	{ key = "pied_de_biche", prix = 1500, braqueur = true },
	{ key = "sac_weed", prix = 2500 },
}

 
 
 
Rc.Ajouts = { "pied_de_biche", "sac_weed" }

 
 
 

 
 
 
function Rc.Info(key)
	if not isstring(key) then return nil end

	local o = O[key]
	if o then
		return {
			key = key, label = o.label or key, desc = o.desc or "", icon = o.icon or "box",
			rayon = o.rayon or "materiel", class = o.class, objet = o,
		}
	end

	 
	 
	local class = string.match(key, "^arme:(.+)$")
	local stored = class and weapons.GetStored(class)
	if stored then
		local name = isstring(stored.PrintName) and stored.PrintName ~= "" and stored.PrintName or class
		if language and language.GetPhrase then name = language.GetPhrase(name) end

		return { key = key, label = name, desc = "", icon = "weapon", rayon = "materiel", class = class }
	end
end

 
function Rc.Catalogue()
	local rows = MRP.Settings and MRP.Settings.Get(Rc.ADDON, "catalogue")

	return istable(rows) and rows or {}
end

function Rc.Ligne(key)
	for _, row in ipairs(Rc.Catalogue()) do
		if row.key == key then return row end
	end
end

 
function Rc.PrixDe(key)
	local row = Rc.Ligne(key)

	return row and math.max(0, math.floor(tonumber(row.prix) or 0)) or nil
end

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get(Rc.ADDON, key)
	if v == nil then return fallback end
	return v
end

Rc.Setting = setting

function Rc.TauxButin() return math.Clamp(tonumber(setting("butin_taux", 70)) or 70, 0, 100) / 100 end
function Rc.VendArmes() return setting("marche_noir", true) == true end


 
 
 

local function register()
	if not (MRP.Vendor and MRP.Vendor.Register) then return end

	MRP.Vendor.Register(Rc.TYPE, {
		label = "Receleur",
		icon = "bag",
		defaultTitle = "Le Receleur",
		model = "models/Humans/Group03/male_07.mdl",
		robbable = false,
		tab = Rc.ADDON,

		 
		 
		 
		person = "Le Receleur",
		ton = "rue",

		onOpen = SERVER and function(ply, npc, entry) return Rc.Open(ply, npc, entry) end or nil,
		canOpen = SERVER and function(ply, npc, entry) return Rc.CanOpen(ply, npc, entry) end or nil,
	})
end

hook.Add("MRP.VendorLoaded", "mrp_receleur", register)
register()

 
 
 

if not MRP.Settings then return end

local S = MRP.Settings

S.Addon(Rc.ADDON, "Receleur",
	"Le seul marchand de l'illégal : ce qu'il vend, ce qu'il rachète. Ses emplacements et leurs horaires se posent au F7 (type « Receleur »).",
	"bag")

local function usine()
	local out = {}

	for _, d in ipairs(Rc.Usine) do
		out[#out + 1] = {
			key = d.key, prix = d.prix or 0, niveau = d.niveau or 0, stock = d.stock or 0,
			limite = d.limite or 0, braqueur = d.braqueur == true,
		}
	end

	return out
end

 
 
S.PoseButton(Rc.ADDON, "Ses emplacements (surface ou égouts) se posent, se déplacent et se règlent dans l'éditeur de pose ({touche:@mrp_pose}) : "
	.. "horaires, « Absent hors horaires », « Joignable par téléphone ». Un seul est occupé à la fois, tiré parmi ceux ouverts.")

S.Register(Rc.ADDON, {
	key = "catalogue", type = "rows", default = usine(), maxrows = 64, maxkey = 64,
	label = "Catalogue",
	help = "Une ligne par article : un objet qu'un addon lui confie, ou un outil ou une arme du serveur, donné en main. "
		.. "Stock : combien il en a par jour de jeu (0 = sans limite), gardé au redémarrage. "
		.. "Limite : combien une même personne peut en prendre par jour (0 = sans limite). "
		.. "Retirer une ligne, c'est ne plus le vendre. Les armes à feu sont au « Marché noir » de l'armurerie.",
	addlabel = "Ajouter un objet…",
	lowerkey = true,
	columns = {
		{ key = "prix", label = "Prix ($)", type = "number", min = 0, max = 10000000, default = 0 },
		{ key = "niveau", label = "Niveau", type = "number", min = 0, max = 100, default = 0 },
		{ key = "stock", label = "Stock / jour", type = "number", min = 0, max = 500, default = 0 },
		{ key = "limite", label = "Par personne", type = "number", min = 0, max = 50, default = 0 },
		{ key = "braqueur", label = "Braqueurs seuls", type = "bool", default = false },
	},
	options = CLIENT and function()
		local out = {}

		for key, o in SortedPairs(O) do
			out[#out + 1] = { value = key, label = o.label or key }
		end

		local tools = {}
		for _, w in ipairs(weapons.GetList()) do
			local class = w.ClassName
			if isstring(class) and #class <= 59 and (w.Spawnable or w.AdminSpawnable) and not O["arme:" .. string.lower(class)] then
				local name = isstring(w.PrintName) and w.PrintName ~= "" and language.GetPhrase(w.PrintName) or class
				tools[#tools + 1] = { value = "arme:" .. string.lower(class), label = "Outil ou arme : " .. name .. " (" .. class .. ")" }
			end
		end
		table.sort(tools, function(a, b) return a.label < b.label end)
		for _, t in ipairs(tools) do out[#out + 1] = t end

		return out
	end or nil,
	seed = function(key)
		local d = O[key] and O[key].defaut

		return d and table.Copy(d) or nil
	end,
})

S.Register(Rc.ADDON, {
	key = "marche_noir", type = "bool", default = true,
	label = "Armes à feu du marché noir",
	help = "Il ouvre sur le catalogue « Marché noir » de l'armurerie (armes, accessoires, recharges), réglé dans l'éditeur de l'armurerie. Décoché : il ne vend que son matériel.",
})

S.Register(Rc.ADDON, {
	key = "butin_taux", type = "number", default = 70, min = 0, max = 100, decimals = 0, suffix = " %",
	label = "Sacs après le coup",
	help = "Pendant un braquage, il rachète les sacs à leur pleine valeur. Une fois le coup fini, il les reprend encore, à cette part de leur valeur (sans les lingots).",
})




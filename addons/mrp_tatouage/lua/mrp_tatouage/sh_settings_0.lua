-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/sh_settings.lua









MRP_Tat = MRP_Tat or {}

local T = MRP_Tat

local function setting(key, fallback)
	if not MRP or not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_tatouage", key)
	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local lookups = {}







local function motifs()
	local list = setting("motifs", nil)
	local cached = lookups.motifs

	if cached and cached.src == list then return cached.map end

	local map = {}

	if istable(list) then
		for _, row in ipairs(list) do
			if istable(row) and isstring(row.key) then map[row.key] = row end
		end
	end

	lookups.motifs = { src = list, map = map }

	return map
end

 
function T.BasePrice(design)
	if not design then return 0 end

	local row = motifs()[design.id]
	local base = row and tonumber(row.prix) or design.price or 1500

	return math.floor(math.max(0, base) * num("price_mult", 1, 0, 20))
end

 
function T.Price(design)
	if not design then return nil end

	local row = motifs()[design.id]
	if row and row.actif == false then return nil end

	return T.BasePrice(design)
end

 
local function ultra(ply, price)
	if not price or not MRP.UltraCosmeticPrice then return price end

	return MRP.UltraCosmeticPrice(ply, price)
end

 
 
function T.PriceFor(ply, design)
	return ultra(ply, T.Price(design))
end








 
local function goldOf(design)
	local row = design and motifs()[design.id]
	local g = row and tonumber(row.gold)

	if g == nil then return design and isnumber(design.gold) and design.gold or 0 end

	return math.max(0, math.floor(g * 1e6 + 0.5))
end

function T.NeedsUnlock(design)
	return design ~= nil and goldOf(design) > 0
end

 
function T.GoldPrice(design)
	if not T.NeedsUnlock(design) then return nil end

	local g = goldOf(design)
	local fn = MRP_Shop and MRP_Shop.GoldPrice
	if not fn then return g end

	return fn("tattoos", design.id, g)
end

 
 
 
 
 
 
function T.RemovePrice(kind, design, ply)
	local min = kind == "scar" and num("price_remove_scar", 3750, 0, 1000000) or num("price_remove", 2500, 0, 1000000)
	local base = T.BasePrice(design)
	local price = math.max(math.floor(min), math.floor(base * num("remove_mult", 1.5, 0, 10) + 0.5))

	return ultra(ply, price)
end

 
function T.Max(kind)
	if kind == "scar" then return math.floor(num("max_scar", 6, 1, T.MaxTattoos)) end

	return math.floor(num("max", 12, 1, T.MaxTattoos))
end

 
 
function T.RegionOpen(id)
	local list = setting("parties", nil)

	for _, row in ipairs(istable(list) and list or {}) do
		if row.key == id then return row.ouvert ~= false end
	end

	return true
end

function T.Distance()
	return num("dist", 1500, 300, 6000)
end

 
 
 

if not MRP or not MRP.Settings then return end

MRP.Settings.Addon("mrp_tatouage", "Tatouages",
	"Les salons de tatouage, les parties du corps qu'on peut tatouer, et les prix.", "palette")

local function register(def) MRP.Settings.Register("mrp_tatouage", def) end

 
 
MRP.Settings.PoseButton("mrp_tatouage",
	"Les tatoueurs (PNJ du salon) se posent, se déplacent, se renomment et se retirent "
		.. "dans l'éditeur de pose ({touche:@mrp_pose}).")

local function staff(action, arg)
	net.Start("mrp_tatouage.Staff")
		MRP.Net.WriteString(action, 16)
		MRP.Net.WriteString(arg or "", T.MaxTitle)
	net.SendToServer()
end

register({
	key = "open_here", type = "action",
	label = "Ouvrir le salon sur place",
	help = "Le salon, sans tatoueur, pour essayer. Les achats restent payants.",
	button = "Ouvrir", icon = "eye", variant = "secondary",
	onClick = CLIENT and function() staff("open") end or nil,
})

register({
	key = "open_clinic", type = "action",
	label = "Ouvrir le chirurgien sur place",
	help = "Les cicatrices, sans chirurgien, pour essayer. Les joueurs, eux, y passent par un vendeur de "
		.. "mrp_style qui vend les expressions (bouton « Cicatrices »). Les achats restent payants.",
	button = "Ouvrir", icon = "eye", variant = "secondary",
	onClick = CLIENT and function() staff("clinic") end or nil,
})

register({
	key = "max_scar", type = "number", default = 6, min = 1, max = T.MaxTattoos,
	label = "Cicatrices par personnage",
	help = "Au plus ce nombre de cicatrices sur un même personnage (en plus des tatouages).",
})

register({
	key = "price_remove_scar", type = "number", default = 3750, min = 0, max = 1000000,
	label = "Chirurgie réparatrice : prix minimum",
	help = "L'effacement d'une cicatrice coûte une part de son prix (réglage « Effacement : part du prix "
		.. "du motif »), jamais moins que ce montant.",
})

register({
	key = "max", type = "number", default = 12, min = 1, max = T.MaxTattoos,
	label = "Tatouages par personnage",
	help = "Au plus ce nombre de tatouages sur un même personnage, toutes parties du corps confondues "
		.. "(plusieurs par partie, c'est permis).",
})

do
	local depart = {}
	for _, r in ipairs(T.Regions) do depart[#depart + 1] = { key = r.id, ouvert = true } end

	register({
		key = "parties", type = "rows", default = depart, depart = true, maxrows = #T.Regions, maxkey = 16,
		label = "Parties du corps",
		help = "Les parties qu'on peut se faire tatouer. Fermée, une partie ne se vend plus ; les tatouages "
			.. "déjà posés y restent.",
		options = function()
			local out = {}
			for _, r in ipairs(T.Regions) do out[#out + 1] = { value = r.id, label = r.name } end
			return out
		end,
		columns = { { key = "ouvert", label = "Ouverte", type = "bool", default = true } },
		 
		migrer = function(ancien)
			local out = {}
			for _, r in ipairs(T.Regions) do out[#out + 1] = { key = r.id, ouvert = ancien("region_" .. r.id) ~= false } end
			return out
		end,
	})
end

register({
	key = "price_mult", type = "number", default = 1, min = 0, max = 20, decimals = 2,
	label = "Multiplicateur des prix",
	help = "Tous les prix des motifs sont multipliés par ce nombre (1 : prix du catalogue).",
})

register({
	key = "price_remove", type = "number", default = 2500, min = 0, max = 1000000,
	label = "Détatouage : prix minimum",
	help = "L'effacement d'un tatouage (au laser) coûte une part de son prix (réglage ci-dessous), "
		.. "jamais moins que ce montant.",
})

register({
	key = "remove_mult", type = "number", default = 1.5, min = 0, max = 10, decimals = 2, suffix = " ×",
	label = "Effacement : part du prix du motif",
	help = "Détatouage et chirurgie réparatrice coûtent ce multiple du prix du motif effacé (1,5 : une fois "
		.. "et demie sa pose). Effacer coûte plus cher que poser.",
})

do
	local depart = {}
	for _, d in ipairs(T.Designs) do
		depart[#depart + 1] = { key = d.id, prix = d.price or 1500, gold = isnumber(d.gold) and d.gold / 1e6 or 0, actif = true }
	end

	register({
		key = "motifs", type = "rows", default = depart, depart = true, maxrows = 512, maxkey = T.MaxDesignId,
		label = "Motifs (tatouages et cicatrices)",
		help = "Une ligne par motif : son prix de pose en dollars (0 : gratuit, multiplié par le réglage "
			.. "ci-dessus), son prix de déblocage en Gold (0 : aucun ; un motif en Gold s'achète une fois "
			.. "dans la boutique en jeu, puis se pose au prix en dollars) et s'il est en vente. Un motif "
			.. "neuf demande son image : il arrive avec une mise à jour, au prix du catalogue tant qu'il n'a pas sa ligne.",
		addlabel = "Ajouter un motif…",
		options = CLIENT and function()
			local out = {}
			for _, d in ipairs(T.Designs) do out[#out + 1] = { value = d.id, label = d.name } end
			return out
		end or nil,
		seed = function(id)
			local d = T.DesignById[id]
			return d and { prix = d.price or 1500, gold = isnumber(d.gold) and d.gold / 1e6 or 0, actif = true } or nil
		end,
		columns = {
			{ key = "prix", label = "Pose ($)", type = "number", min = 0, max = 1000000, decimals = 0, default = 1500 },
			{ key = "gold", label = "Gold", type = "number", min = 0, max = 100, decimals = 2, default = 0 },
			{ key = "actif", label = "En vente", type = "bool", default = true },
		},
		 
		migrer = function(ancien)
			local prices = {}
			for _, row in ipairs(istable(ancien("prices")) and ancien("prices") or {}) do
				if istable(row) and isstring(row.key) then prices[row.key] = row.value end
			end

			local out = {}
			for _, row in ipairs(depart) do
				local c = prices[row.key]
				local copy = table.Copy(row)

				if isstring(c) and c ~= "" then
					local low = string.lower(c)
					if low == "non" or low == "off" or low == "-" then
						copy.actif = false
					else
						local n = tonumber((string.gsub(c, "[%s$€]", "")))
						if n then copy.prix = math.Clamp(math.floor(n), 0, 1000000) end
					end
				end

				out[#out + 1] = copy
			end
			return out
		end,
	})
end

register({
	key = "dist", type = "number", default = 1500, min = 300, max = 6000,
	label = "Portée d'affichage",
	help = "Au-delà de cette distance (en unités), les tatouages des autres joueurs ne se dessinent "
		.. "plus. Plus court, c'est plus léger en mémoire vidéo.",
})


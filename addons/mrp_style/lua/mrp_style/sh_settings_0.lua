-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/sh_settings.lua












MRP_Style = MRP_Style or {}

local S = MRP_Style

local function setting(key, fallback)
	if not MRP or not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_style", key)
	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))
	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end






local lookups = {}

local function pairs2map(key)
	local list = setting(key, nil)
	local cached = lookups[key]

	if cached and cached.src == list then return cached.map end

	local map = {}

	if istable(list) then
		for _, row in ipairs(list) do
			if istable(row) and isstring(row.key) then map[row.key] = row.value end
		end
	end

	lookups[key] = { src = list, map = map }

	return map
end

 
 
 

 
function S.Name(item)
	if not item then return "" end

	local custom = pairs2map("names")[item.id]
	if isstring(custom) and custom ~= "" then return custom end

	return item.name
end

 
 
 
 
function S.Price(item)
	if not item then return nil end

	local custom = pairs2map("prices")[item.id]

	if isstring(custom) and custom ~= "" then
		local low = string.lower(custom)
		if low == "non" or low == "off" or low == "-" then return nil end

		local n = tonumber((string.gsub(custom, "[%s$€]", "")))
		if n then return math.Clamp(math.floor(n), 0, 100000000) end
	end

	local base = num("price_" .. item.kind, S.DefaultPrice[item.kind] or 0, 0, 100000000)
	local tier = S.Tiers[item.tier or ""] or S.Tiers.classique
	local mult = item.tier == "signature" and num("mult_signature", 2, 1, 20) or tier.mult

	return math.floor(base * mult)
end

 
 
 
 
function S.PriceFor(ply, item)
	local price = S.Price(item)
	if not price or not MRP.UltraCosmeticPrice then return price end

	return MRP.UltraCosmeticPrice(ply, price)
end

 
function S.StaffFree()
	return setting("staff_all", true) == true
end

 
function S.AnimDistance()
	return num("anim_dist", 1600, 300, 6000)
end

 
 
 

if not MRP or not MRP.Settings then return end

MRP.Settings.Addon("mrp_style", "Style",
	"Démarches, postures et expressions : ce qui se vend chez le chirurgien et le coach, "
		.. "et à quel prix.",
	"smiley")

local function register(def) MRP.Settings.Register("mrp_style", def) end

 
 
MRP.Settings.PoseButton("mrp_style",
	"Les vendeurs de style (le chirurgien pour les expressions, le coach pour les démarches et "
		.. "postures, le studio pour tout) se posent, se déplacent, se renomment et se retirent dans "
		.. "l'éditeur de pose ({touche:@mrp_pose}).")

 
register({
	key = "open_here", type = "action",
	label = "Ouvrir la boutique sur place",
	help = "Toute la boutique, sans vendeur, pour essayer les styles. Les achats restent payants.",
	button = "Ouvrir", icon = "eye", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_style.Staff")
			MRP.Net.WriteString("open", 16)
			MRP.Net.WriteString("", 4)
		net.SendToServer()
	end or nil,
})

 
register({
	key = "price_walk", type = "number", default = S.DefaultPrice.walk, min = 0, max = 1000000,
	label = "Prix d'une démarche",
	help = "Prix de base d'une démarche classique. Une démarche « signature » coûte ce prix "
		.. "multiplié (réglage plus bas).",
})

register({
	key = "price_run", type = "number", default = S.DefaultPrice.run, min = 0, max = 1000000,
	label = "Prix d'une course",
	help = "Prix de base d'une façon de courir (sprint).",
})

register({
	key = "price_idle", type = "number", default = S.DefaultPrice.idle, min = 0, max = 1000000,
	label = "Prix d'une posture",
	help = "Prix de base d'une posture classique.",
})

register({
	key = "price_face", type = "number", default = S.DefaultPrice.face, min = 0, max = 1000000,
	label = "Prix d'une expression",
	help = "Prix de base d'une expression classique, chez le chirurgien.",
})

register({
	key = "mult_signature", type = "number", default = 2, min = 1, max = 20, decimals = 1,
	label = "Multiplicateur « signature »",
	help = "Les styles signature (animations travaillées, expressions marquées) coûtent le prix "
		.. "de base multiplié par ce nombre.",
})

local function catalogOptions()
	local out = {}

	for _, item in ipairs(S.Catalog) do
		local kind = S.KindById[item.kind]

		out[#out + 1] = {
			value = item.id,
			label = ("%s : %s"):format(kind and kind.one or item.kind, item.name),
		}
	end

	return out
end

register({
	key = "prices", type = "pairlist", default = {},
	maxrows = 96, maxkey = S.MaxId, maxlen = 12, lowerkey = true,
	label = "Prix style par style",
	help = "Remplace le prix calculé d'un style : un montant, 0 pour le rendre gratuit, ou « non » "
		.. "pour le retirer de la vente (ceux qui l'ont déjà le gardent).",
	valuelabel = "Prix, 0 ou non",
	addlabel = "Choisir un style…",
	options = CLIENT and function()
		local out = catalogOptions()
		for _, o in ipairs(out) do o.suggest = tostring(S.Price(S.Get(o.value)) or "non") end
		return out
	end or nil,
})

register({
	key = "names", type = "pairlist", default = {},
	maxrows = 96, maxkey = S.MaxId, maxlen = 28, lowerkey = true,
	label = "Renommer des styles",
	help = "Le nom affiché dans la boutique, à la place de celui d'origine.",
	valuelabel = "Nom affiché",
	addlabel = "Choisir un style…",
	options = CLIENT and function()
		local out = catalogOptions()
		for _, o in ipairs(out) do o.suggest = S.Name(S.Get(o.value)) end
		return out
	end or nil,
})

 
register({
	key = "staff_all", type = "bool", default = true,
	label = "Le staff porte tout sans acheter",
	help = "Les rangs qui ont le privilège mrp_style_all (superadmin par défaut) choisissent "
		.. "n'importe quel style sans l'avoir acheté.",
})

register({
	key = "anim_dist", type = "number", default = 1600, min = 300, max = 6000,
	label = "Portée des démarches et postures",
	help = "Au-delà de cette distance (en unités), les démarches et postures des autres joueurs ne "
		.. "sont plus calculées : on revoit la marche et la pose d'origine. Plus court, c'est plus "
		.. "léger pour les petites machines.",
})


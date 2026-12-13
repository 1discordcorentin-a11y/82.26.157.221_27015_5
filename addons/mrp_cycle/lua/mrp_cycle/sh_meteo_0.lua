-- oink.industries
-- lua source: addons/mrp_cycle/lua/mrp_cycle/sh_meteo.lua



























MRP_Cycle = MRP_Cycle or {}

local C = MRP_Cycle
local ID = "mrp_cycle"

C.Meteo = C.Meteo or {}

local M = C.Meteo

M.NetAdmin = "mrp_cycle.Meteo"
M.NetStatus = "mrp_cycle.MeteoStatus"

M.VarFall = "mrp_meteo.chute"    
M.VarGround = "mrp_meteo.sol"    
M.VarBg = "mrp_meteo.fond"       

MRP.Net.Register(M.NetAdmin)
MRP.Net.Register(M.NetStatus)

 
 
 

local DEFAULTS = {
	start = "01/12",
	stop = "28/02",
	every = 45,           
	background = 0.2,     
	dur_min = 10,
	dur_max = 30,
	density = 0.7,
	settle = 3,           
	melt = 10,            
	visibility = 6000,    
	props = "grass, dirt, gravel, mud, snow",
	words = "grass, dirt, gravel, mud, mulch, ground, soil, leaves, forest",
	spare = "road, asphalt, concrete, sidewalk, street, pavement, curb, wood, flag, wall, brick, tile, "
		.. "roof, metal, glass, carpet, marble, plaster, water, granite, ceiling, floor_wood, interior",
	texture = "nature/snowfloor001a",
	roads = "road, asphalt, street, highway, tarmac, route",
	 
	rate = 320,           
	cap = 700,            
	radius = 650,         
	size_min = 0.9,
	size_max = 1.6,
	near = 45,            
}

M.Textures = {
	{ value = "nature/snowfloor001a", label = "Neige tassée (HL2, snowfloor001a)" },
	{ value = "nature/snowfloor002a", label = "Neige fraîche (HL2, snowfloor002a)" },
	{ value = "nature/snowfloor003a", label = "Neige et traces (HL2, snowfloor003a)" },
}

M.RoadModes = {
	{ value = "deneigees", label = "Déneigées : texture d'origine" },
	{ value = "traces", label = "Neige et traces de pneus" },
	{ value = "neige", label = "Comme le reste du sol" },
}

M.RoadTracks = "nature/snowfloor003a"

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

function M.Enabled()     return setting("neige_on", true) == true end
function M.Random()      return setting("neige_hasard", true) == true end
function M.SeasonGround() return setting("neige_sol", "saison") == "saison" end
function M.Every()       return num("neige_frequence", DEFAULTS.every, 5, 10080) end
function M.Density()     return num("neige_densite", DEFAULTS.density, 0.1, 1) end
function M.Settle()      return num("neige_tenue", DEFAULTS.settle, 0, 120) end
function M.Melt()        return num("neige_fonte", DEFAULTS.melt, 0, 240) end
function M.Visibility()  return num("neige_visibilite", DEFAULTS.visibility, 0, 30000) end
function M.GreySky()     return setting("neige_ciel", true) == true end
function M.Background()  return num("neige_fond", DEFAULTS.background, 0, 1) end
function M.OpenAir()     return setting("neige_dehors", true) == true end

function M.RoadMode()
	local v = setting("neige_routes", "deneigees")

	for _, r in ipairs(M.RoadModes) do
		if r.value == v then return v end
	end

	return "deneigees"
end
function M.FlakeRate()   return num("neige_debit", DEFAULTS.rate, 10, 2000) end
function M.FlakeCap()    return num("neige_plafond", DEFAULTS.cap, 50, 4000) end
function M.FlakeRadius() return num("neige_rayon", DEFAULTS.radius, 150, 3000) end
function M.FlakeNear()   return num("neige_proche", DEFAULTS.near, 0, 300) end

function M.FlakeSize()
	local a = num("neige_taille_min", DEFAULTS.size_min, 0.2, 12)
	local b = num("neige_taille_max", DEFAULTS.size_max, 0.2, 12)

	return math.min(a, b), math.max(a, b)
end

function M.Durations()
	local a = num("neige_duree_min", DEFAULTS.dur_min, 1, 600)
	local b = num("neige_duree_max", DEFAULTS.dur_max, 1, 600)

	return math.min(a, b), math.max(a, b)
end

function M.SnowTexture()
	local v = setting("neige_texture", DEFAULTS.texture)

	for _, t in ipairs(M.Textures) do
		if t.value == v then return v end
	end

	return DEFAULTS.texture
end

 
local function words(key, fallback)
	local out = {}

	for w in string.gmatch(string.lower(tostring(setting(key, fallback) or "")), "[^,;]+") do
		w = string.Trim(w)
		if w ~= "" then out[#out + 1] = w end
	end

	return out
end

function M.Props() return words("neige_matieres", DEFAULTS.props) end
function M.Words() return words("neige_mots", DEFAULTS.words) end
function M.Spare() return words("neige_epargne", DEFAULTS.spare) end
function M.RoadWords() return words("neige_routes_mots", DEFAULTS.roads) end

 
function M.Overrides()
	local out = {}

	for _, row in ipairs(setting("neige_textures", {}) or {}) do
		if istable(row) and isstring(row.key) and row.actif ~= false then
			out[string.lower(row.key)] = row.neige ~= false
		end
	end

	return out
end

 
 
 
local function parseDay(text)
	local d, m = string.match(tostring(text or ""), "^%s*(%d%d?)%s*[/%.%-]%s*(%d%d?)%s*$")

	d, m = tonumber(d), tonumber(m)

	if not d or not m or m < 1 or m > 12 or d < 1 or d > 31 then return nil end

	return m * 100 + d
end

function M.SeasonBounds()
	return parseDay(setting("neige_debut", DEFAULTS.start)), parseDay(setting("neige_fin", DEFAULTS.stop))
end

function M.InSeason(time)
	local a, b = M.SeasonBounds()

	if not a and not b then return true end

	a, b = a or 101, b or 1231

	local t = os.date("*t", time)
	local today = t.month * 100 + t.day

	if a <= b then return today >= a and today <= b end

	return today >= a or today <= b
end

 
function M.FallTarget() return GetGlobal2Float(M.VarFall, 0) end
function M.GroundOn()   return GetGlobal2Bool(M.VarGround, false) end
function M.BgTarget()   return GetGlobal2Float(M.VarBg, 0) end

 
 
 

if not MRP.Settings then return end

local function reg(def) MRP.Settings.Register(ID, def) end

local function send(op, value)
	net.Start(M.NetAdmin)
	net.WriteString(op)
	net.WriteString(value or "")
	net.SendToServer()
end

 
local function aimed(done)
	local ply = LocalPlayer()
	local tr = util.TraceLine({
		start = ply:EyePos(),
		endpos = ply:EyePos() + ply:GetAimVector() * 8000,
		filter = ply,
		mask = MASK_SOLID_BRUSHONLY,
	})

	local name = string.lower(tr.HitTexture or "")

	




	if name == "**displacement**" then
		local prop = string.lower(util.GetSurfacePropName(tr.SurfaceProps) or "")
		local list = M.OfProp and M.OfProp(prop) or {}

		if #list == 0 then
			MRP.Notify("Ce terrain ne donne pas sa texture : la choisir dans « Textures, au cas par cas ».", "warning")
		elseif #list == 1 then
			done(list[1].data)
		else
			MRP.Choose(("Terrain visé (matière %s) : quelle texture ?"):format(prop), list, function(_, _, id) done(id) end,
				{ subtitle = "Un terrain ne dit pas sa texture : celles de la carte qui portent cette matière." })
		end

		return
	end

	if not tr.HitWorld or name == "" or string.sub(name, 1, 2) == "**" or string.find(name, "^tools/") then
		MRP.Notify("Viser le sol, une surface de la carte (pas un objet ni le ciel).", "warning")
		return
	end

	 
	done(string.match(name, "^maps/[^/]+/(.+)_%-?%d+_%-?%d+_%-?%d+$") or name)
end

MRP.Settings.Section(ID, "meteo", "Météo : neige",
	"La neige tombe au hasard pendant la saison choisie ; l'herbe, la terre et le gravier blanchissent, "
	.. "les routes et les trottoirs restent tels quels. Neige et flocons viennent de Half-Life 2 : rien à télécharger.")

reg({ key = "neige_go", type = "action",
	label = "Faire neiger maintenant",
	help = "Lance une chute tout de suite, même hors saison ou si le hasard est coupé. Le sol blanchit aussitôt.",
	button = "Faire neiger", icon = "plus", variant = "primary",
	onClick = CLIENT and function()
		local _, b = M.Durations()

		MRP.Prompt("Faire neiger", "Durée de la chute, en minutes réelles", function(value)
			send("snow", tostring(value))
		end, { numeric = true, min = 1, max = 600, default = b, suffix = " min" })
	end or nil })

reg({ key = "neige_stop", type = "action",
	label = "Arrêter la neige",
	help = "Arrête la chute en cours. « Dégager le sol » rend aussi aux textures leur aspect normal, jusqu'à la prochaine chute.",
	button = "Arrêter", icon = "close", variant = "secondary",
	onClick = CLIENT and function()
		MRP.Choose("Arrêter la neige", {
			{ label = "Arrêter la chute", data = "stop" },
			{ label = "Arrêter la chute et dégager le sol", data = "clear" },
		}, function(_, _, id) send(id) end)
	end or nil })

reg({ key = "neige_status", type = "action",
	label = "État de la météo",
	help = "Saison, chute en cours, sol, et combien de textures blanchissent sur ton écran.",
	button = "Afficher", icon = "info", variant = "secondary",
	onClick = CLIENT and function() send("status") end or nil })

reg({ key = "neige_on", type = "bool", default = true,
	label = "Neige",
	help = "Décoché : plus aucune neige, ni chute ni sol blanc, même lancée à la main." })

reg({ key = "neige_hasard", type = "bool", default = true,
	label = "Chutes de neige au hasard",
	help = "Pendant la saison, la neige se met à tomber d'elle-même de temps en temps. "
		.. "Décoché, elle ne tombe que lancée par le staff." })

reg({ key = "neige_debut", type = "text", default = DEFAULTS.start, maxlen = 5,
	label = "Saison : du",
	help = "Au format JJ/MM. Les deux dates vides : toute l'année." })

reg({ key = "neige_fin", type = "text", default = DEFAULTS.stop, maxlen = 5,
	label = "Saison : au",
	help = "Au format JJ/MM, inclus. Peut tomber l'année suivante (01/12 au 28/02)." })

reg({ key = "neige_sol", type = "choice", default = "saison",
	choices = {
		{ value = "saison", label = "Blanc toute la saison" },
		{ value = "chute", label = "Blanchit pendant une chute, fond ensuite" },
	},
	label = "Sol enneigé",
	help = "Hors saison, une chute lancée à la main suit toujours la seconde règle." })

reg({ key = "neige_frequence", type = "number", default = DEFAULTS.every,
	min = 5, max = 10080, decimals = 0, suffix = " min",
	label = "Une chute en moyenne toutes les",
	help = "Minutes réelles, au hasard autour de cette moyenne." })

reg({ key = "neige_fond", type = "number", default = DEFAULTS.background,
	min = 0, max = 1, decimals = 2,
	label = "Petite neige entre les chutes",
	help = "Pendant la saison, quelques flocons tombent en continu entre deux chutes, sans ciel gris ni brouillard "
		.. "(0,2 : un cinquième d'une pleine chute). 0 : rien ne tombe entre les chutes." })

reg({ key = "neige_duree_min", type = "number", default = DEFAULTS.dur_min,
	min = 1, max = 600, decimals = 0, suffix = " min",
	label = "Durée d'une chute : au moins" })

reg({ key = "neige_duree_max", type = "number", default = DEFAULTS.dur_max,
	min = 1, max = 600, decimals = 0, suffix = " min",
	label = "Durée d'une chute : au plus" })

reg({ key = "neige_densite", type = "number", default = DEFAULTS.density,
	min = 0.1, max = 1, decimals = 2,
	label = "Intensité des chutes",
	help = "1 : chaque chute tombe à plein débit ; une chute au hasard tire son intensité entre 60 et 100 % de cette valeur." })

reg({ key = "neige_tenue", type = "number", default = DEFAULTS.settle,
	min = 0, max = 120, decimals = 0, suffix = " min",
	label = "Le sol blanchit après",
	help = "Minutes de chute au hasard avant que le sol prenne la neige (sol « pendant une chute »). "
		.. "Une chute lancée par le staff blanchit le sol aussitôt." })

reg({ key = "neige_fonte", type = "number", default = DEFAULTS.melt,
	min = 0, max = 240, decimals = 0, suffix = " min",
	label = "Le sol redevient normal après",
	help = "Minutes sans neige avant la fonte (sol « pendant une chute »)." })

reg({ key = "neige_ciel", type = "bool", default = true,
	label = "Ciel gris pendant la chute",
	help = "Le ciel se couvre et le soleil disparaît, progressivement." })

reg({ key = "neige_visibilite", type = "number", default = DEFAULTS.visibility,
	min = 0, max = 30000, decimals = 0, suffix = " u",
	label = "Visibilité sous la neige",
	help = "Le brouillard se rapproche pendant la chute (6 000 u ≈ 120 m). 0 : brouillard de la carte intact." })

MRP.Settings.Section(ID, "meteo_flocons", "Météo : flocons",
	"Ce que chaque joueur voit tomber autour de lui. S'applique tout de suite, sans relancer la chute. "
	.. "Chaque joueur peut encore les couper chez lui : menu Échap, Options, « Flocons de neige ».")

reg({ key = "neige_debit", type = "number", default = DEFAULTS.rate,
	min = 10, max = 2000, decimals = 0, suffix = " /s",
	label = "Flocons par seconde",
	help = "À pleine chute. Plus il y en a, plus la neige est dense." })

reg({ key = "neige_plafond", type = "number", default = DEFAULTS.cap,
	min = 50, max = 4000, decimals = 0,
	label = "Flocons visibles au plus",
	help = "Plafond chez chaque joueur : c'est lui qui garantit que la neige ne fait pas ramer. 700 reste léger." })

reg({ key = "neige_taille_min", type = "number", default = DEFAULTS.size_min,
	min = 0.2, max = 12, decimals = 1,
	label = "Taille des flocons : au moins" })

reg({ key = "neige_taille_max", type = "number", default = DEFAULTS.size_max,
	min = 0.2, max = 12, decimals = 1,
	label = "Taille des flocons : au plus",
	help = "Les flocons tout près de la caméra sont réduits en plus, pour ne pas paraître énormes en première personne." })

reg({ key = "neige_rayon", type = "number", default = DEFAULTS.radius,
	min = 150, max = 3000, decimals = 0, suffix = " u",
	label = "Rayon autour du joueur",
	help = "Plus petit : les mêmes flocons, plus serrés autour de la caméra." })

reg({ key = "neige_proche", type = "number", default = DEFAULTS.near,
	min = 0, max = 300, decimals = 0, suffix = " u",
	label = "Aucun flocon à moins de",
	help = "Autour de la caméra : un flocon qui frôle l'objectif fait une tache blanche." })

MRP.Settings.Section(ID, "meteo_sol", "Météo : ce qui blanchit",
	"Une texture blanchit si elle sert surtout de sol à ciel ouvert (« Sols à ciel ouvert »), ou si sa matière "
	.. "ou son nom figure dans les listes, sauf si son nom contient un mot épargné. Le cas par cas l'emporte sur tout.")

reg({ key = "neige_dehors", type = "bool", default = true,
	label = "Sols à ciel ouvert",
	help = "Trottoirs, places, parkings, toits plats blanchissent aussi : toute texture dont la plus grande partie "
		.. "sert de sol sous le ciel, quel que soit son nom. Murs et sols d'intérieur gardent la leur. "
		.. "Calculé chez chaque joueur, une fois par carte (quelques secondes en tâche de fond)." })

reg({ key = "neige_routes", type = "choice", default = "deneigees",
	choices = M.RoadModes,
	label = "Routes à ciel ouvert",
	help = "Les sols à ciel ouvert dont le nom de texture contient un des mots ci-dessous. Déneigées : la chaussée "
		.. "et ses marquages restent visibles." })

reg({ key = "neige_routes_mots", type = "text", default = DEFAULTS.roads, maxlen = 200,
	label = "Mots qui font une route",
	help = "Dans le nom de la texture, séparés par des virgules." })

reg({ key = "neige_aim_on", type = "action",
	label = "Enneiger la texture visée",
	help = "Vise une surface de la carte : elle blanchira à chaque neige. Sur un terrain, choisir sa texture dans la liste proposée.",
	button = "Enneiger", icon = "target", variant = "secondary",
	onClick = CLIENT and function()
		aimed(function(name) send("aim", "1" .. name) end)
	end or nil })

reg({ key = "neige_aim_off", type = "action",
	label = "Épargner la texture visée",
	help = "Vise une surface de la carte : elle ne blanchira plus jamais. Sur un terrain, choisir sa texture dans la liste proposée.",
	button = "Épargner", icon = "target", variant = "secondary",
	onClick = CLIENT and function()
		aimed(function(name) send("aim", "0" .. name) end)
	end or nil })

 
 
 
local SEED_TEXTURES = {
	{ key = "nature/milground019", neige = false, actif = true },
	 
	{ key = "contagion/concrete/sidewalk003b", neige = false, actif = true },
}

reg({ key = "neige_textures", type = "rows", default = SEED_TEXTURES,
	maxrows = 256, maxkey = 128, lowerkey = true,
	label = "Textures, au cas par cas",
	help = "Ajoutées en visant, ou choisies dans les textures naturelles de la carte. "
		.. "« Blanchit » décoché : la texture est épargnée.",
	addlabel = "Ajouter une texture de la carte…",
	columns = {
		{ key = "neige", label = "Blanchit", type = "bool", default = true },
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
	options = CLIENT and function() return M.Candidates and M.Candidates() or {} end or nil })

reg({ key = "neige_texture", type = "choice", default = DEFAULTS.texture,
	choices = M.Textures,
	label = "Texture de neige" })

reg({ key = "neige_matieres", type = "text", default = DEFAULTS.props, maxlen = 200,
	label = "Matières qui blanchissent",
	help = "Matières Source (surfaceprop) séparées par des virgules : grass, dirt, gravel..." })

reg({ key = "neige_mots", type = "text", default = DEFAULTS.words, maxlen = 300,
	label = "Noms de texture qui blanchissent",
	help = "Un de ces mots dans le nom de la texture suffit." })

reg({ key = "neige_epargne", type = "text", default = DEFAULTS.spare, maxlen = 400,
	label = "Mots épargnés",
	help = "Une texture dont le nom contient un de ces mots ne blanchit jamais (routes, trottoirs, murs, toits)." })


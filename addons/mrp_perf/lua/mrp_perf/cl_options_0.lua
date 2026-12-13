-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_options.lua






















local P = MRP_Perf

local KEEP = { value = "keep", label = "Inchangé" }

P.Groups = {
	{ id = "cpu",     label = "Processeur" },
	{ id = "light",   label = "Ombres et lumières" },
	{ id = "world",   label = "Monde" },
	{ id = "fx",      label = "Effets" },
	{ id = "weapons", label = "Armes" },
	{ id = "players", label = "Joueurs et véhicules" },
}

P.Presets = {
	{ id = "off", short = "Votre jeu tel quel", label = "Aucun",
		help = "Vos réglages de jeu, sans rien y toucher." },
	{ id = "balanced", short = "Gain sans rien voir", label = "Équilibré",
		help = "Le rendu multicœur, le flou de mouvement coupé et les joueurs au-delà de 115 m masqués : l'image ne change presque pas." },
	{ id = "performance", short = "Le bon compromis", label = "Performances",
		help = "Ombres simplifiées, moins d'impacts et de corps au sol, joueurs très lointains masqués, véhicules allégés." },
	{ id = "max", short = "Pour les petites machines", label = "Maximal",
		help = "Tout ce qui coûte est coupé. Pour les machines qui peinent vraiment." },
	{ id = "custom", short = "Option par option", label = "Personnalisé",
		help = "Vos propres choix, option par option." },
}

P.PresetById = {}
for _, p in ipairs(P.Presets) do P.PresetById[p.id] = p end

 
if P.Choice.preset ~= "auto" and not P.PresetById[P.Choice.preset or ""] then P.Choice.preset = "off" end

 
local SERVER_DEFAULTS = { off = true, balanced = true, performance = true }

 
 
function P.EffectivePreset()
	local id = P.Choice.preset

	if id ~= "auto" then return id end

	local def = P.Setting("default_preset")

	return SERVER_DEFAULTS[def] and def or "off"
end

 
function P.FollowsServer()
	return P.Choice.preset == "auto"
end

 
 
 

 
function P.CullFloor()
	local v = P.Setting("cull_min")

	if v == "off" then return false end

	return tonumber(v) or 0
end

 
 
 
 
 
 
 

local glideOrig

local function glideConfig()
	return Glide and Glide.Config or nil
end

local GLIDE_LIGHT = {
	reduceTireParticles = true,
	maxSkidMarkPieces = 100,
	maxTireRollPieces = 60,
}

local function glideSet(values)
	local cfg = glideConfig()
	if not cfg then return end

	glideOrig = glideOrig or {}

	local skid = false

	for key, value in pairs(values) do
		if glideOrig[key] == nil then glideOrig[key] = cfg[key] end
		if cfg[key] ~= value and (key == "maxSkidMarkPieces" or key == "maxTireRollPieces") then skid = true end

		cfg[key] = value
	end

	if skid and cfg.ApplySkidMarkLimits then cfg:ApplySkidMarkLimits(true) end
end

local function glideRestore(keys)
	local cfg = glideConfig()
	if not cfg or not glideOrig then return end

	local skid = false

	for _, key in ipairs(keys) do
		if glideOrig[key] ~= nil then
			if key == "maxSkidMarkPieces" or key == "maxTireRollPieces" then skid = true end

			cfg[key] = glideOrig[key]
			glideOrig[key] = nil
		end
	end

	if skid and cfg.ApplySkidMarkLimits then cfg:ApplySkidMarkLimits(true) end
end

 
 
 

P.Options = {

	 

	{
		id = "multicore", group = "cpu", kind = "toggle",
		label = "Rendu multicœur",
		help = "Répartit le rendu sur plusieurs cœurs du processeur au lieu d'un seul. Sur un serveur chargé, c'est presque toujours le plus gros gain.",
		warn = "Sur certaines machines : scintillements ou plantages. Il est coupé tout seul si votre jeu se ferme brutalement deux fois de suite.",
		cvars = function(on)
			if not on then return nil end

			return {
				gmod_mcore_test = "1",
				mat_queue_mode = "-1",
				cl_threaded_bone_setup = "1",
				cl_threaded_client_leaf_system = "1",
				r_threaded_client_shadow_manager = "1",
				r_threaded_particles = "1",
				r_threaded_renderables = "1",
				r_queued_ropes = "1",
				studio_queue_mode = "1",
				snd_mix_async = "1",
			}
		end,
		presets = { balanced = true, performance = true, max = true },
	},

	 

	{
		id = "shadows", group = "light", kind = "choice",
		label = "Ombres des objets et des personnages",
		 
		 
		help = "Moins nombreuses : 8 ombres au plus à la fois, les plus proches. Aucune : plus d'ombre du tout. Les ombres de la carte, elles, ne changent pas.",
		choices = {
			KEEP,
			{ value = "simple", label = "Moins nombreuses" },
			{ value = "none", label = "Aucune" },
		},
		cvars = function(v)
			if v == "simple" then return { r_shadowmaxrendered = "8" } end
			if v == "none" then return { r_shadows = "0" } end
		end,
		presets = { performance = "simple", max = "none" },
	},

	{
		id = "flashlight", group = "light", kind = "toggle",
		label = "Phares des véhicules sans ombres",
		help = "Les phares des véhicules éclairent toujours, mais sans projeter d'ombres. La nuit, avec plusieurs véhicules autour de vous, le gain est net.",
		 
		 
		apply = function() glideSet({ headlightShadows = false }) end,
		restore = function() glideRestore({ "headlightShadows" }) end,
		presets = { performance = true, max = true },
	},

	{
		id = "dlights", group = "light", kind = "toggle",
		label = "Lumières dynamiques",
		help = "Coupe les éclairages passagers : flammes des tirs, explosions, certains gyrophares.",
		warn = "Les gyrophares et les tirs n'éclairent plus ce qui les entoure.",
		cvars = function(on)
			if on then return { r_dynamic = "0" } end
		end,
		presets = { max = true },
	},

	 

	{
		id = "detail", group = "world", kind = "choice",
		label = "Herbe et petits détails au sol",
		help = "Touffes d'herbe et petits éléments posés par la carte, dessinés jusqu'à une certaine distance.",
		choices = {
			KEEP,
			{ value = "near", label = "Moins loin" },
			{ value = "none", label = "Aucun" },
		},
		cvars = function(v)
			if v == "near" then return { cl_detaildist = "600", cl_detailfade = "200" } end
			if v == "none" then return { cl_detaildist = "0", cl_detailfade = "0" } end
		end,
		presets = { performance = "near", max = "none" },
	},

	{
		id = "sky3d", group = "world", kind = "toggle",
		label = "Décor lointain du ciel",
		help = "Les immeubles et reliefs dessinés à l'horizon (skybox 3D) ne le sont plus. Gain surtout en extérieur.",
		cvars = function(on)
			if on then return { r_3dsky = "0" } end
		end,
		presets = { max = true },
	},

	{
		id = "water", group = "world", kind = "toggle",
		label = "Reflets de l'eau",
		help = "L'eau ne reflète plus le décor, ce qui évite de dessiner la scène une seconde fois.",
		cvars = function(on)
			if on then return { r_waterdrawreflection = "0" } end
		end,
		presets = { max = true },
	},

	{
		id = "ropes", group = "world", kind = "toggle",
		label = "Câbles de la carte simplifiés",
		help = "Fils électriques et câbles tendus de la carte dessinés plus simplement, sans transparence sur les bords. Une rue en compte des dizaines.",
		cvars = function(on)
			if on then return { rope_smooth = "0", r_ropetranslucent = "0" } end
		end,
		presets = { performance = true, max = true },
	},

	{
		id = "clprops", group = "world", kind = "toggle",
		label = "Objets décoratifs de la carte",
		help = "Les petits objets physiques que la carte ne fait exister que chez vous (canettes, cartons) ne sont plus créés.",
		cvars = function(on)
			if on then return { cl_phys_props_enable = "0" } end
		end,
		presets = { max = true },
	},

	 

	{
		id = "decals", group = "fx", kind = "choice",
		label = "Impacts, sang et tags",
		help = "Combien de marques restent sur les murs et les modèles avant que les plus anciennes ne s'effacent.",
		choices = {
			KEEP,
			{ value = "less", label = "Moins nombreux" },
			{ value = "min", label = "Minimum" },
		},
		cvars = function(v)
			if v == "less" then return { r_decals = "256", r_maxmodeldecal = "20" } end
			if v == "min" then return { r_decals = "64", r_maxmodeldecal = "8" } end
		end,
		presets = { performance = "less", max = "min" },
	},

	{
		id = "cleardecals", group = "fx", kind = "choice",
		label = "Nettoyage automatique des murs",
		help = "Efface régulièrement impacts, sang et tags chez vous. Les autres joueurs ne voient aucune différence.",
		choices = {
			KEEP,
			{ value = 10, label = "Toutes les 10 minutes" },
			{ value = 4, label = "Toutes les 4 minutes" },
		},
		apply = function(minutes) P.SetDecalCleaning(minutes) end,
		restore = function() P.SetDecalCleaning(nil) end,
		presets = { performance = 10, max = 4 },
	},

	{
		id = "ragdolls", group = "fx", kind = "choice",
		label = "Corps au sol",
		help = "Nombre de corps gardés après une mort. Les joueurs à terre en attente des secours ne sont pas concernés : ils restent toujours.",
		choices = {
			KEEP,
			{ value = "less", label = "8 au plus" },
			{ value = "min", label = "4 au plus" },
		},
		cvars = function(v)
			if v == "less" then return { g_ragdoll_maxcount = "8" } end
			if v == "min" then return { g_ragdoll_maxcount = "4" } end
		end,
		presets = { performance = "less", max = "min" },
	},


	{
		id = "debris", group = "fx", kind = "toggle",
		 
		 
		label = "Débris des objets cassés",
		help = "Un objet cassé laisse 4 morceaux au plus, et plus aucune douille du jeu de base au sol (celles des armes du serveur ont leur propre réglage).",
		cvars = function(on)
			if on then return { props_break_max_pieces = "4", cl_ejectbrass = "0" } end
		end,
		presets = { performance = true, max = true },
	},

	{
		id = "viewfx", group = "fx", kind = "toggle",
		label = "Effets d'écran de la vue",
		help = "Couleurs ternies quand vous êtes blessé, et flou des balles qui frôlent : deux passes de post-traitement sur toute l'image. Le battement de cœur et le claquement des balles restent.",
		warn = "Vous voyez moins bien que vous êtes blessé : surveillez la jauge de vie.",
		available = function() return GetConVar("mrp_viewfx_lowhealth") ~= nil end,
		cvars = function(on)
			if on then return { mrp_viewfx_lowhealth = "0", mrp_viewfx_near = "0" } end
		end,
		presets = { max = true },
	},

	{
		id = "motionblur", group = "fx", kind = "toggle",
		label = "Flou de mouvement",
		help = "Coupe le flou appliqué quand la caméra tourne vite.",
		cvars = function(on)
			if on then return { mat_motion_blur_enabled = "0" } end
		end,
		presets = { balanced = true, performance = true, max = true },
	},

	 

	{
		id = "tfa_fx", group = "weapons", kind = "choice",
		label = "Effets des armes",
		help = "Fumée au bout du canon et à l'éjection, flou des gaz, flou de profondeur en visée, douilles qui restent au sol. Minimum coupe aussi les impacts et ricochets propres aux armes.",
		choices = {
			KEEP,
			{ value = "less", label = "Allégés" },
			{ value = "min", label = "Minimum" },
		},
		available = function() return GetConVar("cl_tfa_fx_muzzlesmoke") ~= nil end,
		cvars = function(v)
			if v ~= "less" and v ~= "min" then return nil end

			local out = {
				cl_tfa_fx_muzzlesmoke = "0",
				cl_tfa_fx_muzzleflashsmoke = "0",
				cl_tfa_fx_ejectionsmoke = "0",
				cl_tfa_fx_gasblur = "0",
				cl_tfa_fx_ads_dof = "0",
				cl_tfa_fx_ads_dof_hd = "0",
				cl_tfa_inspection_bokeh = "0",
				cl_tfa_fx_ejectionlife = "4",
				cl_tfa_laser_trails = "0",
			}

			if v == "min" then
				out.cl_tfa_fx_ejectionlife = "1"
				out.cl_tfa_fx_impact_enabled = "0"
				out.cl_tfa_fx_impact_ricochet_enabled = "0"
				out.cl_tfa_ballistics_fx_bullet = "0"
			end

			return out
		end,
		presets = { performance = "less", max = "min" },
	},

	{
		id = "tfa_scope", group = "weapons", kind = "choice",
		label = "Image des lunettes",
		help = "Une lunette redessine toute la scène une seconde fois, dans le cercle. En définition réduite, l'image y est un peu moins nette et la visée bien moins coûteuse.",
		choices = {
			KEEP,
			{ value = "1", label = "Moitié" },
			{ value = "2", label = "Quart" },
		},
		available = function() return GetConVar("cl_tfa_3dscope_quality") ~= nil end,
		cvars = function(v)
			if v == "1" or v == "2" then return { cl_tfa_3dscope_quality = v } end
		end,
		presets = { performance = "1", max = "2" },
	},

	 

	{
		id = "cull", group = "players", kind = "choice",
		label = "Joueurs lointains",
		help = "Au-delà de cette distance, les autres joueurs et leur arme ne sont plus dessinés chez vous. Dès que vous visez ou passez par une lunette, tout le monde réapparaît.",
		warn = "Vous ne verrez plus les silhouettes très lointaines : à éviter si vous jouez tireur d'élite.",
		choices = {
			KEEP,
			{ value = 6000, label = "Au-delà de 115 m" },
			{ value = 4000, label = "Au-delà de 75 m" },
			{ value = 2600, label = "Au-delà de 50 m" },
		},
		available = function()
			if P.CullFloor() == false then return false, "interdit par le serveur" end

			return true
		end,
		 
		allows = function(v)
			local floor = P.CullFloor()

			return v == "keep" or (floor ~= false and tonumber(v) >= floor)
		end,
		 
		 
		clamp = function(v)
			local floor = P.CullFloor()

			if v == "keep" or floor == false then return v end

			return math.max(tonumber(v) or 0, floor)
		end,
		apply = function(dist) P.SetCull(dist) end,
		restore = function() P.SetCull(nil) end,
		presets = { balanced = 6000, performance = 6000, max = 4000 },
	},

	{
		id = "accessories", group = "players", kind = "choice",
		label = "Accessoires des autres joueurs",
		help = "Distance jusqu'à laquelle chapeaux, lunettes et sacs restent dessinés, en part de celle fixée par le serveur.",
		choices = {
			KEEP,
			{ value = "0.6", label = "60 %" },
			{ value = "0.35", label = "35 %" },
		},
		available = function() return GetConVar("mrp_accessories_distance") ~= nil end,
		cvars = function(v)
			if v ~= "keep" then return { mrp_accessories_distance = v } end
		end,
		presets = { performance = "0.6", max = "0.35" },
	},

	{
		id = "holsters", group = "players", kind = "choice",
		label = "Armes rangées des autres",
		help = "Distance jusqu'à laquelle les armes portées dans le dos, à la hanche ou à la ceinture restent dessinées, en part de celle fixée par le serveur.",
		choices = {
			KEEP,
			{ value = "0.6", label = "60 %" },
			{ value = "0.35", label = "35 %" },
		},
		available = function() return GetConVar("mrp_holsters_distance") ~= nil end,
		cvars = function(v)
			if v ~= "keep" then return { mrp_holsters_distance = v } end
		end,
		presets = { performance = "0.6", max = "0.35" },
	},

	{
		id = "glide", group = "players", kind = "toggle",
		label = "Véhicules : fumée et traces allégées",
		help = "Moins de fumée de pneus, qui dure moins longtemps, et moins de traces de freinage gardées au sol.",
		available = function() return glideConfig() ~= nil end,
		apply = function() glideSet(GLIDE_LIGHT) end,
		restore = function() glideRestore(table.GetKeys(GLIDE_LIGHT)) end,
		presets = { performance = true, max = true },
	},

	{
		id = "bodycam", group = "players", kind = "toggle",
		label = "Bodycam : enregistrement léger",
		help = "Pour les forces de l'ordre : la bodycam enregistre en qualité basse, ce qui coûte bien moins d'images par seconde.",
		available = function() return GetConVar("mrp_bodycam_qualite") ~= nil end,
		cvars = function(on)
			if on then return { mrp_bodycam_qualite = "1" } end
		end,
		presets = { performance = true, max = true },
	},
}

P.OptionById = {}

for _, opt in ipairs(P.Options) do
	P.OptionById[opt.id] = opt

	 
	 
	local names, seen = {}, {}
	local values = opt.kind == "toggle" and { true } or {}

	if opt.kind == "choice" then
		for _, c in ipairs(opt.choices) do values[#values + 1] = c.value end
	end

	if opt.cvars then
		for _, v in ipairs(values) do
			for name in pairs(opt.cvars(v) or {}) do
				if not seen[name] then
					seen[name] = true
					names[#names + 1] = name
				end
			end
		end
	end

	opt.cvarNames = names
end

 
function P.OffValue(opt)
	return opt.kind == "toggle" and false or "keep"
end

function P.IsOff(v)
	return v == nil or v == false or v == "keep"
end


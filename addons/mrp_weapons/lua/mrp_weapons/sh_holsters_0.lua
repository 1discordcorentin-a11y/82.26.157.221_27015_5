-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_holsters.lua
































MRP_Weapons = MRP_Weapons or {}
MRP_Weapons.Holsters = MRP_Weapons.Holsters or {}

local H = MRP_Weapons.Holsters

H.SyncKey = "mrp_weapons.holsters"
H.Privilege = "mrp_weapons_holsters"

 
 
H.MaxOffset = 16
H.MaxClassLength = 64
H.MaxOverrides = 256

 
 
H.Places = {
	long    = { "dos1", "dos2" },
	big     = { "dos2", "dos1" },
	pistol  = { "cuisse" },
	melee   = { "hanche" },
	grenade = { "ceinture" },
}

 
H.CatOrder = { long = 1, big = 2, pistol = 3, melee = 4, grenade = 5 }

H.CatLabel = {
	long    = "Armes longues",
	big     = "Outils et armes de mêlée encombrants",
	pistol  = "Armes de poing",
	melee   = "Armes de mêlée courtes",
	grenade = "Grenades",
}

 
H.DefaultRule = {
	long    = "cp",
	big     = "cp",
	pistol  = "all",
	melee   = "cp",
	grenade = "cp",
}

if MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(H.Privilege, "superadmin", "Régler les armes rangées visibles sur les joueurs")
end

 
 
 

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_weapons", key)
	if v == nil then return fallback end
	return v
end

function H.Enabled()
	return setting("holster_on", true) == true
end

 
function H.Distance()
	return math.Clamp(tonumber(setting("holster_dist", 900)) or 900, 300, 5000)
end

 
 
function H.FullDistance()
	return math.Clamp(tonumber(setting("holster_full_dist", 400)) or 400, 0, 5000)
end

 
function H.MaxDisplays()
	return math.Clamp(math.floor(tonumber(setting("holster_max", 24)) or 24), 0, 64)
end

function H.Rule(cat)
	local v = setting("holster_vis_" .. cat, H.DefaultRule[cat] or "none")
	if v ~= "all" and v ~= "cp" and v ~= "none" then return "none" end
	return v
end

 
function H.IsLaw(ply)
	return IsValid(ply) and ply.isCP and ply:isCP() == true or false
end







H.HideJobsDefault = "acu"

local hideRaw, hideSet

 
function H.HideJobs()
	local raw = setting("holster_hide_jobs", H.HideJobsDefault)
	if not isstring(raw) then raw = "" end

	if raw ~= hideRaw then
		hideRaw = raw
		hideSet = {}

		for _, piece in ipairs(string.Explode(",", raw)) do
			local cmd = string.lower(string.Trim(piece))
			if cmd ~= "" then hideSet[cmd] = true end
		end
	end

	return hideSet
end

 
function H.HiddenByJob(ply)
	if not IsValid(ply) then return false end

	local set = H.HideJobs()
	if next(set) == nil then return false end

	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local cmd = job and job.command and string.lower(job.command)

	return cmd ~= nil and set[cmd] == true
end

 
function H.VisibleOn(ply, cat)
	if H.HiddenByJob(ply) then return false end

	local rule = H.Rule(cat)
	if rule == "all" then return true end
	if rule == "cp" then return H.IsLaw(ply) end
	return false
end

 
 
 

 
function H.Overrides()
	local o = (SERVER and H.ServerOverrides) or (MRP.Sync and MRP.Sync.Get and MRP.Sync.Get(H.SyncKey))
	return istable(o) and o or {}
end

 
 
 
 
 
 
function H.Info(class)
	local def = H.Defaults and H.Defaults[class]
	if def then return def end

	local swep = weapons.GetStored(class)
	if not swep or not isstring(swep.WorldModel) or swep.WorldModel == "" then return nil end
	if not weapons.IsBasedOn(class, "tfa_gun_base") then return nil end

	 
	 
	if weapons.IsBasedOn(class, "tfa_mw19_shield_base") then return nil end

	local cat = swep.Slot == 1 and "pistol" or ((swep.Slot == 2 or swep.Slot == 3) and "long" or nil)
	if not cat then return nil end

	H.Generated = H.Generated or {}
	H.Generated[class] = H.Generated[class] or { cat = cat, rot = Angle(0, 0, 0), generated = true }

	return H.Generated[class]
end

 
function H.PlacesOf(class, info)
	local o = H.Overrides()[class]
	local places = H.Places[info.cat] or {}

	if o and isstring(o.slot) and H.Slots[o.slot] then
		local out = { o.slot }
		for _, s in ipairs(places) do
			if s ~= o.slot then out[#out + 1] = s end
		end
		return out
	end

	return places
end

 
function H.Shown(class, info)
	local o = H.Overrides()[class]
	if o and o.off ~= nil then return not o.off end
	return not info.off
end

 
function H.Delta(class)
	local o = H.Overrides()[class]
	local d = o and o.d

	if not istable(d) then return vector_origin, angle_zero end

	return Vector(tonumber(d[1]) or 0, tonumber(d[2]) or 0, tonumber(d[3]) or 0),
		Angle(tonumber(d[4]) or 0, tonumber(d[5]) or 0, tonumber(d[6]) or 0)
end

 
 
 
 
function H.Clean(class, raw)
	if not isstring(class) or #class == 0 or #class > H.MaxClassLength then return nil, "Arme inconnue." end
	if not H.Info(class) then return nil, "Cette arme n'a pas d'étui possible." end
	if not istable(raw) then return nil, "Retouche illisible." end

	local out = {}

	if raw.slot ~= nil then
		if not isstring(raw.slot) or not H.Slots[raw.slot] then return nil, "Emplacement inconnu." end
		out.slot = raw.slot
	end

	if raw.off ~= nil then out.off = raw.off == true end

	local d = {}
	for i = 1, 6 do
		local v = tonumber(istable(raw.d) and raw.d[i] or 0) or 0
		if v ~= v or v == math.huge or v == -math.huge then v = 0 end
		if i <= 3 then
			v = math.Clamp(v, -H.MaxOffset, H.MaxOffset)
		else
			v = math.NormalizeAngle(v)
		end
		d[i] = math.Round(v, 2)
	end
	out.d = d

	return out
end

 
 
 

if not MRP.Settings then return end

local RULES = {
	{ value = "all",  label = "Visible sur tout le monde" },
	{ value = "cp",   label = "Visible sur les forces de l'ordre seulement" },
	{ value = "none", label = "Jamais visible" },
}

MRP.Settings.Section("mrp_weapons", "holsters", "Armes rangées visibles",
	"Une arme portée mais pas tenue en main se voit sur le personnage : "
	.. "fusils dans le dos, pistolet à la hanche, mêlée à la ceinture.")

MRP.Settings.Register("mrp_weapons", {
	key = "holster_on", type = "bool", default = true,
	label = "Afficher les armes rangées",
	help = "Coupe tout l'affichage d'un coup, pour tout le monde.",
})

for _, cat in ipairs({ "long", "big", "pistol", "melee", "grenade" }) do
	MRP.Settings.Register("mrp_weapons", {
		key = "holster_vis_" .. cat, type = "choice", default = H.DefaultRule[cat],
		choices = RULES,
		label = H.CatLabel[cat],
		help = cat == "pistol"
			and "Par défaut sur tout le monde : le port d'arme se joue au RP (licence, contrôle)."
			or "Par défaut sur les forces de l'ordre seulement : un civil ne montre pas ce qu'il cache.",
	})
end

MRP.Settings.Register("mrp_weapons", {
	key = "holster_hide_jobs", type = "jobs", default = H.HideJobsDefault, maxlen = 400,
	label = "Métiers sans armes visibles",
	help = "Sur ces métiers, aucune arme rangée ne se voit, quelle que soit la règle ci-dessus : "
		.. "un agent en civil reste discret. Par défaut l'A.C.U.",
})

MRP.Settings.Register("mrp_weapons", {
	key = "holster_dist", type = "number", default = 900,
	min = 300, max = 5000, step = 100, suffix = " u",
	label = "Distance d'affichage",
	help = "Au-delà, les armes rangées ne sont plus dessinées : à cette distance "
		.. "elles ne se lisent plus, et chacune coûte quelques modèles à l'image.",
})

MRP.Settings.Register("mrp_weapons", {
	key = "holster_full_dist", type = "number", default = 400,
	min = 0, max = 5000, step = 50, suffix = " u",
	label = "Arme complète jusqu'à",
	help = "Plus près, l'arme se voit avec ses accessoires (lunette, silencieux, chargeur) ; "
		.. "plus loin et jusqu'à la distance d'affichage, son corps seul, qui coûte un modèle au lieu de trois à neuf.",
})

MRP.Settings.Register("mrp_weapons", {
	key = "holster_max", type = "number", default = 24,
	min = 0, max = 64, step = 1,
	label = "Armes rangées dessinées à la fois",
	help = "Au-delà, les joueurs les plus loin passent leur tour. 24 servent les douze joueurs "
		.. "les plus proches à deux armes chacun.",
})

MRP.Settings.Register("mrp_weapons", {
	key = "holster_edit", type = "action",
	label = "Régler la position d'une arme rangée",
	help = "Ouvre l'éditeur sur votre personnage : choisir l'arme, son emplacement, "
		.. "la décaler ou la tourner, la masquer. Enregistré pour tout le serveur ; "
		.. "« Valeurs de base » rend la position calculée.",
	button = "Ouvrir l'éditeur", icon = "weapon", variant = "primary",
	onClick = CLIENT and function() H.OpenEditor() end or nil,
})


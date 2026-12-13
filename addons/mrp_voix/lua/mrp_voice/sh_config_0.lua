-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_voice/sh_config.lua











MRP_Voice = MRP_Voice or {}

local V = MRP_Voice

 
V.UNITS_PER_METER = 1 / 0.01905

 
 
 

V.MODE_WHISPER = 1
V.MODE_NORMAL  = 2
V.MODE_SHOUT   = 3
V.MODE_MEGAPHONE = 4
V.MODE_CABIN = 5

 
V.Modes = {
	[V.MODE_WHISPER] = { id = "whisper", label = "Chuchoter", setting = "range_whisper", icon = "voice_whisper" },
	[V.MODE_NORMAL]  = { id = "normal",  label = "Parler",    setting = "range_normal",  icon = "voice_talk" },
	[V.MODE_SHOUT]   = { id = "shout",   label = "Crier",     setting = "range_shout",   icon = "voice_shout" },

	 
	 
	[V.MODE_MEGAPHONE] = { id = "megaphone", label = "Mégaphone", setting = "range_megaphone",
		icon = "voice_megaphone", special = true },

	 
	 
	 
	 
	[V.MODE_CABIN] = { id = "vehicule", label = "Véhicule", meters = 20,
		icon = "voice_cabin", file = "ic26_dash_body.png", special = true, cabin = true },
}

 
V.Cycle = {
	[V.MODE_NORMAL]    = V.MODE_SHOUT,
	[V.MODE_SHOUT]     = V.MODE_MEGAPHONE,
	[V.MODE_MEGAPHONE] = V.MODE_CABIN,
	[V.MODE_CABIN]     = V.MODE_WHISPER,
	[V.MODE_WHISPER]   = V.MODE_NORMAL,
}








V.NW_MEGAPHONE = "mrp_voice_megaphone"

 
function V.CanUseMode(ply, mode)
	local def = V.Modes[mode]
	if not def then return false end
	if not def.special then return true end

	if def.cabin then
		if V.Opt("cabin") == false then return false end

		local veh = V.CabinOf(ply)

		return veh ~= nil and V.CabinAllowed(veh)
	end

	return IsValid(ply) and ply:GetNW2Bool(V.NW_MEGAPHONE, false)
end

 
function V.NextMode(ply)
	local m = V.Cycle[V.ModeOf(ply)] or V.MODE_NORMAL

	for _ = 1, 5 do
		if V.CanUseMode(ply, m) then return m end
		m = V.Cycle[m]
	end

	return V.MODE_NORMAL
end

V.NW_MODE = "mrp_voice_mode"

 
 
 
 
 
 
 
function V.CabinOf(ply)
	if not IsValid(ply) or not ply.GetVehicle then return nil end

	local seat = ply:GetVehicle()
	if not IsValid(seat) or seat:GetNWBool("playerdynseat", false) then return nil end

	local root = seat:GetParent()
	if not IsValid(root) or root.IsGlideVehicle ~= true then return nil end

	return root
end















local typeRows, vehicleRows
local typeAllowed, vehicleAllowed = {}, {}

local function rowsMap(rows, map)
	for k in pairs(map) do map[k] = nil end
	if not istable(rows) then return end

	for _, row in ipairs(rows) do
		if istable(row) and isstring(row.key) then map[row.key] = row.cabin ~= false end
	end
end

 
function V.GlideTypeKey(vtype)
	if not (Glide and Glide.VEHICLE_TYPE) then return nil end

	for name, id in pairs(Glide.VEHICLE_TYPE) do
		if id == vtype then return string.lower(name) end
	end
end

 
function V.CabinAllowed(veh)
	local rows = V.Opt("cabin_vehicles")
	if rows ~= vehicleRows then vehicleRows = rows; rowsMap(rows, vehicleAllowed) end

	local own = vehicleAllowed[string.lower(veh:GetClass())]
	if own ~= nil then return own end

	rows = V.Opt("cabin_types")
	if rows ~= typeRows then typeRows = rows; rowsMap(rows, typeAllowed) end

	local tkey = V.GlideTypeKey(veh.VehicleType)
	if tkey and typeAllowed[tkey] ~= nil then return typeAllowed[tkey] end

	return true
end

 
function V.InCabin(ply)
	return V.ModeOf(ply) == V.MODE_CABIN
end






V.NW_LINK = "mrp_voice_link"

function V.LinkOf(ply)
	local other = IsValid(ply) and ply:GetNW2Entity(V.NW_LINK) or NULL
	return IsValid(other) and other or nil
end












V.Bridges = V.Bridges or {}











V.BridgeTalkers = V.BridgeTalkers or {}

 
function V.AddBridge(id, fn, canTalk)
	V.Bridges[id] = isfunction(fn) and fn or nil
	V.BridgeTalkers[id] = isfunction(fn) and isfunction(canTalk) and canTalk or nil
end

 
function V.Bridged(listener, talker)
	for _, fn in pairs(V.Bridges) do
		if fn(listener, talker) then return true end
	end

	return false
end

 
 
 
 
 
 
 

V.Defaults = {
	enabled       = true,
	range_normal  = 11,
	modes         = true,
	range_whisper = 3,
	range_shout   = 25,
	range_megaphone = 80,
	range_megaphone_hand = 40,
	megaphone_walls = true,
	cabin         = true,
	 
	 
	cabin_types   = { { key = "motorcycle", cabin = false } },
	cabin_vehicles = {},
	mode_key      = "KEY_J",    
	walls         = "cut",
	muffle        = 35,
	fade_start    = 60,
	edge_volume   = 35,
	ring          = true,
	ring_time     = 2.5,
}

 
function V.Opt(key)
	if MRP and MRP.Settings then
		local v = MRP.Settings.Get("mrp_voice", key)
		if v ~= nil then return v end
	end

	return V.Defaults[key]
end

 
 
 

 
function V.ModeOf(ply)
	if not V.Opt("modes") then return V.MODE_NORMAL end

	local m = IsValid(ply) and ply:GetNW2Int(V.NW_MODE, V.MODE_NORMAL) or V.MODE_NORMAL

	if not V.Modes[m] or not V.CanUseMode(ply, m) then return V.MODE_NORMAL end

	return m
end

 
function V.RangeMeters(mode)
	local def = V.Modes[mode] or V.Modes[V.MODE_NORMAL]

	if def.meters then return def.meters end

	return tonumber(V.Opt(def.setting)) or V.Defaults.range_normal
end














V.HandMegaphones = { dsr_megaphone = true }

 
function V.HandMegaphone(ply)
	if not IsValid(ply) or not ply.GetActiveWeapon then return false end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not V.HandMegaphones[wep:GetClass()] then return false end

	return wep.GetTurnedOn ~= nil and wep:GetTurnedOn() == true
end

 
function V.IsMegaphone(ply)
	return V.ModeOf(ply) == V.MODE_MEGAPHONE or V.HandMegaphone(ply)
end

 
function V.MegaphoneWalls()
	return V.Opt("megaphone_walls") ~= false
end

 
function V.RangeOf(ply)
	local meters = V.RangeMeters(V.ModeOf(ply))

	if V.HandMegaphone(ply) then
		meters = math.max(meters, tonumber(V.Opt("range_megaphone_hand")) or V.Defaults.range_megaphone_hand)
	end

	return meters * V.UNITS_PER_METER
end

 
 
 













V.WALL_THIN = 16
local WALL_MASK = bit.band(MASK_SOLID_BRUSHONLY, bit.bnot(CONTENTS_GRATE))
local WALL_HOPS = 4    

local wallResult, backResult = {}, {}
local wallTrace = { mask = WALL_MASK, collisiongroup = COLLISION_GROUP_WORLD, output = wallResult }
local backTrace = { mask = WALL_MASK, collisiongroup = COLLISION_GROUP_WORLD, output = backResult }

 
 
 
function V.WallFraction(from, to, filter)
	local delta = to - from
	local len = delta:Length()
	if len < 1 then return nil end

	local dir = delta / len
	local start = from

	wallTrace.filter = filter

	for _ = 1, WALL_HOPS do
		wallTrace.start = start
		wallTrace.endpos = to
		util.TraceLine(wallTrace)

		if not wallResult.HitWorld then return nil end

		local hit = wallResult.HitPos
		local frac = (hit - from):Length() / len

		if wallResult.HitTexture ~= "**studio**" or wallResult.StartSolid then return frac end

		 
		 
		local probe = hit + dir * (V.WALL_THIN + 1)
		backTrace.start = probe
		backTrace.endpos = hit
		util.TraceLine(backTrace)

		 
		 
		if backResult.StartSolid or backResult.HitTexture ~= "**studio**" then return frac end

		start = backResult.HitPos + dir
		if (start - from):Dot(dir) >= len then return nil end
	end

	 
	return (wallResult.HitPos - from):Length() / len
end

 
 
 











V.KeyChoices = {
	{ value = "none",  label = "Aucune (commande mrp_voice_mode)" },
	{ value = "KEY_J", label = "J" },
	{ value = "KEY_B", label = "B (aussi le zoom du jeu et la vue en combat)" },
	{ value = "KEY_N", label = "N (aussi le point mort en véhicule)" },
	{ value = "KEY_H", label = "H (aussi les phares et les coups de grâce)" },
	{ value = "KEY_K", label = "K (aussi la remorque en véhicule)" },
	{ value = "KEY_L", label = "L (aussi la sirène en véhicule)" },
	{ value = "KEY_I", label = "I (aussi le moteur en véhicule)" },
	{ value = "KEY_O", label = "O" },
	{ value = "KEY_P", label = "P" },
}

if MRP and MRP.Settings then
	local Settings = MRP.Settings

	Settings.Addon("mrp_voice", "Voix de proximité",
		"Qui entend qui, à quelle distance, et à travers quoi.", "mic")

	local function number(key, label, help, min, max, suffix)
		Settings.Register("mrp_voice", {
			key = key, type = "number", default = V.Defaults[key],
			min = min, max = max, decimals = 0, suffix = suffix,
			label = label, help = help,
		})
	end

	Settings.Register("mrp_voice", {
		key = "enabled", type = "bool", default = V.Defaults.enabled,
		label = "Voix de proximité",
		help = "Coupée, DarkRP reprend la main avec les réglages de settings.lua",
	})

	number("range_normal", "Portée de la voix",
		"Distance à laquelle on entend un joueur qui parle normalement", 2, 60, " m")

	Settings.Register("mrp_voice", {
		key = "modes", type = "bool", default = V.Defaults.modes,
		label = "Chuchoter et crier",
		help = "Une touche fait passer de parler à crier, puis à chuchoter",
	})

	number("range_whisper", "Portée en chuchotant", "Assez courte pour une confidence", 1, 20, " m")
	number("range_shout", "Portée en criant", "Pour se faire entendre d'un bout à l'autre d'une rue", 5, 80, " m")
	number("range_megaphone", "Portée du mégaphone",
		"Le haut-parleur d'un véhicule de police : un policier en service, un seul par véhicule, passe en mode Mégaphone avec la même touche", 20, 150, " m")
	number("range_megaphone_hand", "Portée du mégaphone à main",
		"Le mégaphone du casier de la police, allumé en main (clic gauche)", 5, 150, " m")

	Settings.Register("mrp_voice", {
		key = "megaphone_walls", type = "bool", default = V.Defaults.megaphone_walls,
		label = "Le mégaphone traverse les murs",
		help = "Véhicule ou à main : annonces et négociations s'entendent de l'autre côté des murs, dans la portée du mégaphone. "
			.. "Les appartements instanciés restent isolés",
	})

	Settings.Register("mrp_voice", {
		key = "cabin", type = "bool", default = V.Defaults.cabin,
		label = "Mode Véhicule",
		help = "Assis dans un véhicule, la même touche propose ce mode : on n'entend et on n'est entendu que de ceux du véhicule. "
			.. "Le mégaphone, la radio et le téléphone passent toujours",
	})

	 
	 
	local TYPE_LABELS = {
		car = "Voitures", motorcycle = "Motos et vélos", helicopter = "Hélicoptères",
		plane = "Avions", tank = "Chars", boat = "Bateaux",
	}

	local function glideTypes()
		local out = {}

		for name, id in pairs(Glide and Glide.VEHICLE_TYPE or {}) do
			local key = string.lower(name)
			if id ~= 0 then out[#out + 1] = { value = key, label = TYPE_LABELS[key] or name } end
		end

		table.SortByMember(out, "label", true)

		return out
	end

	local function glideVehicles()
		local out = {}

		for class, t in pairs(list.Get("GlideVehicles") or {}) do
			local name = istable(t) and isstring(t.Name) and t.Name ~= "" and t.Name or class
			local cat = istable(t) and isstring(t.Category) and t.Category ~= "" and (" - " .. t.Category) or ""

			out[#out + 1] = { value = string.lower(class), label = name .. cat }
		end

		table.SortByMember(out, "label", true)

		return out
	end

	Settings.Register("mrp_voice", {
		key = "cabin_types", type = "rows", default = V.Defaults.cabin_types,
		maxrows = 16, maxkey = 32, lowerkey = true,
		label = "Mode Véhicule par type",
		help = "Un type absent de la liste offre le mode Véhicule. Décochez ceux où l'on doit rester entendu de tous "
			.. "(une moto n'a pas d'habitacle)",
		addlabel = "Ajouter un type…",
		columns = { { key = "cabin", label = "Mode Véhicule", type = "bool", default = true } },
		options = CLIENT and glideTypes or nil,
	})

	Settings.Register("mrp_voice", {
		key = "cabin_vehicles", type = "rows", default = V.Defaults.cabin_vehicles,
		maxrows = 160, maxkey = 64, lowerkey = true,
		label = "Mode Véhicule : exceptions",
		help = "Un véhicule de cette liste passe avant son type : une décapotable sans mode Véhicule, "
			.. "un scooter couvert avec",
		addlabel = "Ajouter un véhicule…",
		columns = { { key = "cabin", label = "Mode Véhicule", type = "bool", default = false } },
		options = CLIENT and glideVehicles or nil,
	})

	Settings.Register("mrp_voice", {
		key = "mode_key", type = "choice", default = V.Defaults.mode_key,
		choices = V.KeyChoices,
		label = "Touche de changement de portée",
		help = "Les joueurs peuvent aussi lier la commande mrp_voice_mode à la touche de leur choix",
	})

	Settings.Register("mrp_voice", {
		key = "ring", type = "bool", default = V.Defaults.ring,
		label = "Montrer la portée au sol",
		help = "Au changement de mode, un anneau dessine jusqu'où porte la voix, murs compris",
	})

	Settings.Register("mrp_voice", {
		key = "ring_time", type = "number", default = V.Defaults.ring_time,
		min = 1, max = 6, decimals = 1, suffix = " s",
		label = "Durée de l'anneau et des icônes",
		help = "Temps pendant lequel la portée reste affichée après un changement de mode",
	})

	Settings.Register("mrp_voice", {
		key = "walls", type = "choice", default = V.Defaults.walls,
		choices = {
			{ value = "cut",    label = "Les murs coupent la voix" },
			{ value = "muffle", label = "Les murs étouffent la voix" },
			{ value = "none",   label = "Les murs ne changent rien" },
		},
		label = "Murs de la carte",
		help = "Les portes, props et vitres étouffent toujours, sans couper",
	})

	number("muffle", "Volume à travers un obstacle",
		"Porte, prop, eau. Une vitre laisse passer deux fois plus", 0, 100, " %")
	number("fade_start", "Début de l'atténuation",
		"Part de la portée à partir de laquelle la voix baisse avec la distance", 0, 100, " %")
	number("edge_volume", "Volume en limite de portée",
		"Ce qu'il reste de la voix juste avant qu'elle ne soit plus transmise", 0, 100, " %")
end


-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_garage.lua






































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
 

T.GarageCategories = {
	{ id = "equipment", name = "Équipement", icon = "tool",
		help = "Ce qui s'installe dans le garage. Se range et se repose sans perte." },
	{ id = "supplies", name = "Fournitures", icon = "box",
		help = "Ce que le travail consomme. Chaque fourniture se range sur un meuble : "
			.. "étagère pour les pots et les kits, rack pour les pneus." },
}

T.GarageCategoryByID = {}
for _, c in ipairs(T.GarageCategories) do T.GarageCategoryByID[c.id] = c end






















T.GarageItems = {
	{
		id = "lift", kind = "entity", class = T.LiftClass or "mrp_tuning_lift",
		name = "Pont élévateur", category = "equipment", icon = "arrowup",
		help = "La mécanique : quatre colonnes, on y monte en roulant, la voiture se cale seule "
			.. "et le plateau se met à la hauteur du travail. Il faut 6 m sur 3 de sol plat.",
		model = T.LiftModel or "models/modernlyrp/tuning/pont_4c_01.mdl",
		price = T.LiftPrice or 15000, max = 1, yaw = 0, flat = 8,
	},
	{
		 
		 
		 
		id = "compressor", kind = "entity", class = "mrp_tuning_compressor",
		name = "Compresseur", category = "equipment", icon = "gauge",
		help = "Obligatoire pour peindre : le pistolet s'y branche. Il rend aussi le cliquet "
			.. "et le changement de pneus plus rapides. Touche {touche:+use} : marche et arrêt.",
		model = "models/modernlyrp/tuning/compresseur_01.mdl", modelKey = "CompressorModel",
		price = 4000, max = 2, yaw = 180, flat = 10,
	},
	{
		id = "shelf", kind = "entity", class = "mrp_tuning_shelf",
		name = "Étagère d'atelier", category = "equipment", icon = "box",
		help = "Range les pots de peinture et les kits de réparation, à la vue de tous. Chaque étagère "
			.. "agrandit le stock ; sans étagère posée à portée, pots et kits ne servent pas.",
		model = "models/modernlyrp/tuning/etagere_01.mdl",
		price = 2500, max = 2, yaw = 180, flat = 6,
	},
	{
		id = "tyrerack", kind = "entity", class = "mrp_tuning_tyrerack",
		name = "Rack à pneus", category = "equipment", icon = "tuning_tyres",
		help = "Range les pneus neufs, à la vue de tous. Sans rack posé à portée, les pneus ne servent pas.",
		model = "models/modernlyrp/tuning/rack_pneus_01.mdl",
		price = 2000, max = 1, yaw = 180, flat = 6,
	},
	{
		id = "paint", kind = "consumable", storage = "shelf",
		name = "Pot de peinture", category = "supplies", icon = "palette",
		help = "Un pot par couche de carrosserie peinte au pistolet. Se range sur l'étagère : "
			.. "le stock maximum est la place de vos étagères, et il en faut une posée à portée.",
		model = "models/modernlyrp/tuning/pot_peinture_01.mdl",
		price = 150, max = 40,
	},
	{
		id = "repairkit", kind = "consumable", storage = "shelf",
		name = "Kit de réparation", category = "supplies", icon = "medkit",
		help = "La caisse à outils : à revendre à un joueur (touche {touche:+menu_context}, « Vendre un kit »), qui répare "
			.. "lui-même son moteur, ou à utiliser sur une réparation (touche {touche:+reload}, clé anglaise en main). "
			.. "Se range sur l'étagère, comme les pots.",
		model = "models/modernlyrp/tuning/kit_reparation_01.mdl",
		price = 400, max = 10,
	},
	{
		id = "tyre", kind = "consumable", storage = "tyrerack",
		name = "Pneu neuf", category = "supplies", icon = "tuning_tyres",
		help = "Un pneu par pneu crevé réparé, ou une roue de secours revendue à un joueur (touche {touche:+menu_context}, "
			.. "« Vendre un kit »). Se range sur le rack à pneus : le stock maximum est sa place, "
			.. "et il faut un rack posé à portée.",
		model = "models/modernlyrp/tuning/pneu_01.mdl",
		price = 250, max = 16,
	},
}

T.GarageItemByID = {}
T.GarageItemByClass = {}

for i, item in ipairs(T.GarageItems) do
	item.order = i
	T.GarageItemByID[item.id] = item

	if item.class then T.GarageItemByClass[item.class] = item end
end

 
function T.GarageModel(id)
	local item = T.GarageItemByID[id]
	if not item then return nil end

	local m = item.modelKey and T[item.modelKey]

	return isstring(m) and m ~= "" and m or item.model
end

 
function T.GarageItemOf(ent)
	return IsValid(ent) and T.GarageItemByClass[ent:GetClass()] or nil
end

 
 
 

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_tuning", key)

	if v == nil then return fallback end

	return v
end

local function number(key, fallback, min, max)
	local v = tonumber(setting(key, fallback))

	if not v or v ~= v then return fallback end

	return math.Clamp(v, min, max)
end

 
function T.GaragePrice(id)
	local item = T.GarageItemByID[id]
	if not item then return 0 end

	 
	return math.floor(math.Clamp(T.RowValue("garage_articles", id, "prix") or item.price, 0, 1000000))
end

 
 
 
 
 
 
 
 
function T.GarageMax(id, ply)
	local item = T.GarageItemByID[id]
	if not item then return 0 end

	if item.storage and T.StorageCapacity then
		local home = item.storage
		local n

		if IsValid(ply) and SERVER and T.GarageOwned then
			n = T.GarageOwned(ply, home)
		elseif CLIENT and (not ply or ply == LocalPlayer()) and T.GarageOwnedCount then
			n = T.GarageOwnedCount(home)
		else
			n = T.GarageMax(home)
		end

		return math.floor(T.StorageCapacity(id) * n)
	end

	return math.floor(math.Clamp(T.RowValue("garage_articles", id, "limite") or item.max or 0, 0, 100))
end

 
function T.GarageResale()
	return number("garage_resale", 50, 0, 100) / 100
end

 
function T.GarageResalePrice(id)
	return math.floor(T.GaragePrice(id) * T.GarageResale())
end

 
function T.PneumaticBonus()
	return number("garage_pneumatic", 1.5, 1, 4)
end

 
 
function T.CompressorRequired()
	return setting("garage_compressor_required", true) == true
end

 
function T.GarageZoneCheck()
	return setting("garage_zone_check", true) == true
end

 
function T.GarageZoneRadius()
	return math.floor(number("garage_zone_radius", 1200, 100, 10000))
end

 
function T.GarageZonePad()
	return math.floor(number("garage_zone_pad", 700, 100, 5000))
end

 
if T.RegisterGarageSettings then T.RegisterGarageSettings(T.GarageItems) end

 
 
 

 
T.GaragePlaceReach = 320












function T.GarageInZone(pos, zones)
	if zones == true then return true end
	if not istable(zones) then return false end

	for _, z in ipairs(zones) do
		if z.k == "s" and isvector(z.c) and isnumber(z.r) then
			if pos:DistToSqr(z.c) <= z.r * z.r then return true end
		elseif z.k == "b" and isvector(z.lo) and isvector(z.hi) then
			if pos:WithinAABox(z.lo, z.hi) then return true end
		end
	end

	return false
end

 
local function groundAt(pos, up, down)
	local tr = util.TraceLine({
		start = pos + Vector(0, 0, up or 40),
		endpos = pos - Vector(0, 0, down or 80),
		mask = MASK_PLAYERSOLID_BRUSHONLY,
	})

	if not tr.Hit or tr.StartSolid then return nil end

	return tr.HitPos, tr.HitNormal
end

T.GarageGroundAt = groundAt

 
function T.GarageReachFor(id)
	local item = T.GarageItemByID[id]

	return item and item.reach or T.GaragePlaceReach
end

 
 
 
 
function T.GarageOriginFor(id, pos, yaw)
	local item = T.GarageItemByID[id]
	if not item or not item.aimAt or not isvector(pos) then return pos end

	local off = Vector(item.aimAt)
	off:Rotate(Angle(0, yaw or 0, 0))

	return pos - off
end

 
 
 
 
 
 
 
 
 
 
function T.GarageCheckSpot(ply, id, pos, yaw, mins, maxs, zones)
	local item = T.GarageItemByID[id]

	if not item or item.kind ~= "entity" then return false, "Cet article ne se pose pas" end
	if not isvector(pos) or not isnumber(yaw) then return false, "Visez le sol" end
	if not isvector(mins) or not isvector(maxs) then return false, "Modèle introuvable" end

	local reach = T.GarageReachFor(id)

	if ply:GetShootPos():DistToSqr(pos) > (reach + 24) ^ 2 then
		return false, "Trop loin : approchez-vous"
	end

	local ground, normal = groundAt(T.GarageOriginFor(id, pos, yaw))

	if not ground or normal.z < 0.8 then return false, "Posez-le sur un sol plat" end

	if not T.GarageInZone(ground, zones) then
		return false, "Seulement au garage, ou dans une propriété dont vous avez les clés"
	end

	





	local ang = Angle(0, yaw, 0)
	local tol = item.flat or 8
	local lenX, lenY = maxs.x - mins.x, maxs.y - mins.y
	local nx = math.Clamp(math.ceil(lenX / 150), 1, 8)
	local ny = math.Clamp(math.ceil(lenY / 150), 1, 8)

	for i = 0, nx do
		for j = 0, ny do
			if i == 0 or j == 0 or i == nx or j == ny or (nx > 2 or ny > 2) then
				local lp = Vector(mins.x + lenX * i / nx, mins.y + lenY * j / ny, 0)
				local p = LocalToWorld(lp, angle_zero, ground, ang)
				local g = groundAt(p, 40 + tol, 40 + tol)

				if not g or math.abs(g.z - ground.z) > tol then
					return false, "Le sol n'est pas plat sous tout l'objet"
				end
			end
		end
	end

	







	local long = lenX >= lenY
	local w = math.min(lenX, lenY)
	local hs = math.max(w / 2 / 1.4143, 4)
	local z0 = math.max(mins.z, 0) + tol + 2
	local z1 = math.max(maxs.z - 2, z0 + 8)
	local n = math.max(1, math.ceil((long and lenX or lenY) / w))
	local hz = (z1 - z0) / 2

	for i = 0, n - 1 do
		local f = n == 1 and 0.5 or (i / (n - 1))
		local lx = long and Lerp(f, mins.x + w / 2, maxs.x - w / 2) or (mins.x + maxs.x) / 2
		local ly = long and (mins.y + maxs.y) / 2 or Lerp(f, mins.y + w / 2, maxs.y - w / 2)
		local c = LocalToWorld(Vector(lx, ly, z0 + hz), angle_zero, ground, ang)

		local tr = util.TraceHull({
			start = c, endpos = c,
			mins = Vector(-hs, -hs, -hz), maxs = Vector(hs, hs, hz),
			mask = MASK_SOLID,
			filter = ply,
		})

		if tr.Hit or tr.StartSolid then
			return false, "Pas la place : quelque chose gêne"
		end
	end

	return true, nil, ground
end


-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_tariff.lua




















































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning







T.TariffKinds = {
	{
		id = "engine", name = "Réparation du moteur", unit = "par réparation", icon = "gauge",
		help = "Le moteur remis en état, quel que soit le nombre de tranches.",
		min = 300, max = 1500,
	},
	{
		id = "body", name = "Réparation de la carrosserie", unit = "par réparation", icon = "tuning_armor",
		help = "Les chocs redressés à la clé anglaise, quel que soit le nombre de tranches.",
		min = 200, max = 1200,
	},
	{
		id = "tyres", name = "Changement de pneu", unit = "par pneu", icon = "tuning_tyres",
		help = "Chaque pneu crevé remplacé.",
		min = 100, max = 500,
	},
	{
		id = "part", name = "Pose d'une pièce", unit = "par pièce", icon = "tool",
		help = "Une pièce montée ou déposée à la clé à cliquet.",
		min = 200, max = 1000,
	},
	{
		id = "paint", name = "Pose de peinture", unit = "par couche", icon = "palette",
		help = "Chaque couche de carrosserie posée au pistolet.",
		min = 100, max = 700,
	},
}

T.TariffByID = {}
for _, k in ipairs(T.TariffKinds) do T.TariffByID[k.id] = k end

 
T.TariffNW = "mrp_tuning.tariff."

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_tuning", key)
	v = tonumber(v)

	if not v or v ~= v then return fallback end

	return v
end

 
 
 
 
 
function T.TariffBounds(kind)
	local def = T.TariffByID[kind]
	if not def then return 0, 0 end

	local cap = T.LabourMax and T.LabourMax() or 100000
	 
	local lo = math.Clamp(math.floor(T.RowValue("tarifs", kind, "min") or def.min), 0, 20000)
	local hi = math.Clamp(math.floor(T.RowValue("tarifs", kind, "max") or def.max), 0, 100000)

	hi = math.min(hi, cap)
	lo = math.min(lo, hi)

	return lo, hi
end

 
function T.TariffClamp(kind, amount)
	local lo, hi = T.TariffBounds(kind)

	amount = tonumber(amount)
	if not amount or amount ~= amount then return lo end

	return math.Clamp(math.floor(amount), lo, hi)
end

 
function T.TariffRef(kind)
	local lo, hi = T.TariffBounds(kind)

	return math.Clamp(math.floor((lo + hi) / 20 + 0.5) * 10, lo, hi)
end

 
 
 
 
 
 
function T.TariffOf(ply, kind)
	if not T.TariffByID[kind] then return 0 end

	local raw = IsValid(ply) and ply:GetNW2Int(T.TariffNW .. kind, 0) or 0

	if raw <= 0 then return T.TariffRef(kind) end

	return T.TariffClamp(kind, raw - 1)
end

 
function T.TariffIsSet(ply, kind)
	return IsValid(ply) and ply:GetNW2Int(T.TariffNW .. tostring(kind), 0) > 0
end




















 
T.LabourCoefDefaults = {
	{ key = "ModernlyRP 1", coef = 100 },    
	{ key = "ModernlyRP 2", coef = 130 },    
	{ key = "ModernlyRP 3", coef = 150 },    
	{ key = "ModernlyRP 4", coef = 140 },    
	{ key = "ModernlyRP 5", coef = 200 },    
	{ key = "ModernlyRP 6", coef = 120 },    
	{ key = "ModernlyRP 7", coef = 110 },    
	{ key = "ModernlyRP 8", coef = 90 },     
	{ key = "ModernlyRP 9", coef = 130 },    
}

T.LabourCoefMin, T.LabourCoefMax = 10, 1000

local function classOf(vehicle)
	if isstring(vehicle) then return vehicle ~= "" and vehicle or nil end
	if IsEntity(vehicle) and IsValid(vehicle) then return vehicle:GetClass() end
end

 
 
 
function T.LabourCategoryOf(vehicle)
	local class = classOf(vehicle)

	for _ = 1, 8 do
		local stored = class and scripted_ents.GetStored(class)
		local t = stored and stored.t
		if not t then return nil end

		local cat = t.GlideCategory
		if isstring(cat) and cat ~= "" then return cat end

		class = t.Base
	end
end

 
function T.LabourCategoryName(cat)
	local def = CLIENT and list.Get("GlideCategories")[cat]
	local name = istable(def) and isstring(def.name) and def.name or tostring(cat or "")

	return (string.gsub(name, "^ModernlyRP %- ", ""))
end

local function rowCoef(key, setting)
	local rows = MRP.Settings and MRP.Settings.Get("mrp_tuning", setting)
	if not istable(rows) then return nil end

	for _, row in ipairs(rows) do
		if istable(row) and row.key == key then
			local c = tonumber(row.coef)
			if c and c == c then return math.Clamp(math.floor(c), T.LabourCoefMin, T.LabourCoefMax) end
		end
	end
end

 
 
 
 
 
function T.LabourCoef(vehicle)
	local class = classOf(vehicle)
	if not class then return 100 end

	local own = rowCoef(string.lower(class), "labour_coef_vehicle")
	if own then return own, "vehicle" end

	local cat = T.LabourCategoryOf(class)
	local byCat = cat and rowCoef(cat, "labour_coef_category")
	if byCat then return byCat, cat end

	return 100, cat
end

 
function T.LabourCoefFactor(coef)
	local s = string.format("%.2f", (tonumber(coef) or 100) / 100):gsub("0+$", ""):gsub("%.$", "")

	return "×" .. string.gsub(s, "%.", ",")
end

 
 
 
function T.LabourCoefNote(vehicle)
	local coef, by = T.LabourCoef(vehicle)
	if coef == 100 then return nil end

	local what = by == "vehicle" and "Cette voiture" or (by and T.LabourCategoryName(by)) or "Cette voiture"

	return ("%s : vos tarifs %s."):format(what, T.LabourCoefFactor(coef))
end

 
 
 
 
 
 
 
 
 
 
function T.TariffLabour(ply, units, vehicle)
	local total, detail = 0, {}
	local coef = vehicle and T.LabourCoef(vehicle) or 100

	for _, k in ipairs(T.TariffKinds) do
		local n = math.floor(tonumber(istable(units) and units[k.id]) or 0)

		if n > 0 then
			local amount = T.TariffOf(ply, k.id) * math.min(n, 64)

			if coef ~= 100 then amount = math.floor(amount * coef / 1000 + 0.5) * 10 end

			detail[k.id] = amount
			total = total + amount
		end
	end

	local cap = T.LabourMax and T.LabourMax() or total

	return math.min(total, cap), detail
end

 
 
 
 
 
 
function T.TariffRepairUnits(kinds, cond)
	local units = {}

	if not istable(kinds) then return units end

	if kinds.body then units.body = 1 end
	if kinds.engine then units.engine = 1 end

	if kinds.tyres then
		units.tyres = math.max(1, istable(cond) and istable(cond.tyres) and #cond.tyres or 1)
	end

	return units
end

 
if T.RegisterTariffSettings then T.RegisterTariffSettings(T.TariffKinds) end
if T.RegisterLabourCoefSettings then T.RegisterLabourCoefSettings(T.LabourCoefDefaults) end


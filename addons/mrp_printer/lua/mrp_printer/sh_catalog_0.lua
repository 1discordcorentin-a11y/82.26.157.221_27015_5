-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/sh_catalog.lua









local P = MRP_Printer
local L = P.Limits

 
 
 

local function int(v, lo, hi, def)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return def end
	return math.Clamp(math.floor(v), lo, hi)
end

local function real(v, lo, hi, def)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return def end
	return math.Clamp(v, lo, hi)
end

local function line(v, max)
	if not isstring(v) then return "" end
	if MRP.CleanLine then return MRP.CleanLine(v, max) end
	return string.Trim(string.sub(v:gsub("%c", ""), 1, max))
end

 
function P.CleanID(v)
	 
	 
	if isstring(v) and string.lower(string.Trim(v)) == "rack" then return nil end

	return MRP.CleanID(v, { min = 2, max = 24 })
end

 
function P.CleanModel(v)
	if not isstring(v) then return "" end
	if string.Trim(v) == "" then return "" end

	return MRP.CleanModel(v, L.model)
end

 
 
 
 
function P.DefaultUpgradePrices(price)
	local out = {}

	for _, def in ipairs(P.Upgrades) do
		if def.share then
			local levels = {}
			for i = 1, def.max do levels[i] = math.max(1, math.Round((tonumber(price) or 0) * def.share)) end
			out[def.key] = levels
		end
	end

	return out
end

 
 
 
function P.CleanType(t)
	if not istable(t) then return nil, "type illisible" end

	local id = P.CleanID(t.id)
	if not id then return nil, "identifiant invalide (2 à 24 caractères : a-z, 0-9, _)" end

	local name = line(t.name, L.name)
	if MRP.Length and MRP.Length(name) < 2 or #name < 2 then return nil, "nom trop court" end

	local model = P.CleanModel(t.model)
	if not model then return nil, "chemin de modèle refusé" end

	local col = istable(t.color) and t.color or {}
	local income, overclock = {}, {}

	for i = 1, 4 do
		income[i] = int(istable(t.income) and t.income[i], 0, L.income, 0)
	end

	for i = 1, 3 do
		overclock[i] = int(istable(t.overclock) and t.overclock[i], 0, L.upgrade, 0)
	end

	 
	 
	local price = int(t.price, 0, L.price, 0)
	local upgrades = P.DefaultUpgradePrices(price)

	for key, levels in pairs(upgrades) do
		local given = istable(t.upgrades) and t.upgrades[key]

		for i = 1, #levels do
			levels[i] = int(istable(given) and given[i], 0, L.upgrade, levels[i])
		end
	end

	local jobs, seen = {}, {}

	for _, cmd in ipairs(istable(t.jobs) and t.jobs or {}) do
		if #jobs >= L.jobs then break end

		if isstring(cmd) and cmd:match("^[%w_]+$") and #cmd <= 48 and not seen[cmd] then
			seen[cmd] = true
			jobs[#jobs + 1] = cmd
		end
	end

	return {
		id          = id,
		name        = name,
		color       = { r = int(col.r, 0, 255, 255), g = int(col.g, 0, 255, 255), b = int(col.b, 0, 255, 255) },
		sort        = int(t.sort, 0, L.sort, 100),
		f4          = t.f4 ~= false,
		price       = price,
		max         = int(t.max, 1, L.max, 1),
		level       = int(t.level, 0, L.level, 0),
		jobs        = jobs,
		income      = income,
		overclock   = overclock,
		upgrades    = upgrades,
		storage     = int(t.storage, 1, L.storage, 1),
		storageStep = int(t.storageStep, 0, L.storage, 0),
		drain       = real(t.drain, 0, L.drain, 0),
		recharge    = int(t.recharge, 0, L.upgrade, 0),
		repair      = int(t.repair, 0, L.upgrade, 0),
		health      = int(t.health, 1, L.health, 100),
		model       = model,
		skin        = int(t.skin, 0, L.skin, 0),
		tint        = t.tint ~= false,
	}
end

 
 
 

 
function P.Catalog()
	local data = SERVER and P.Types or MRP.Sync.Get(P.SyncKey)

	return istable(data) and istable(data.types) and data.types or {}
end

function P.Type(id)
	for _, t in ipairs(P.Catalog()) do
		if t.id == id then return t end
	end
end

function P.ModelOf(t)
	local model = (t and t.model ~= "" and t.model) or P.DefaultModel
	return P.ModelAlias and P.ModelAlias[model] or model
end

 
local PLAIN = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["î"] = "i", ["ï"] = "i",
	["ô"] = "o", ["ö"] = "o", ["ù"] = "u", ["û"] = "u", ["ü"] = "u", ["ç"] = "c",
	["À"] = "a", ["Â"] = "a", ["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Î"] = "i", ["Ô"] = "o", ["Ù"] = "u", ["Û"] = "u", ["Ç"] = "c",
}

 
 
function P.SkinOf(t, model)
	local skin = t and tonumber(t.skin) or 0
	if skin > 0 then return skin end

	local words = P.BodySkins[model or P.ModelOf(t)]
	if not t or not words then return 0 end

	for _, text in ipairs({ t.name or "", t.id or "" }) do
		local plain = text:gsub("[\195\194][\128-\191]", PLAIN):lower()
		for word in plain:gmatch("%a+") do
			if words[word] then return words[word] end
		end
	end

	return 0
end

 
 
 

 
function P.Income(t, oc)
	return t.income[math.Clamp((oc or 0) + 1, 1, 4)] or 0
end

function P.Capacity(t, lvl)
	return t.storage + t.storageStep * (lvl or 0)
end

function P.MaxHealth(t, lvl)
	 
	return math.floor(t.health * (1 + P.ArmorStep * (lvl or 0)) + 0.5)
end

 
 
 
function P.UpgradePrice(t, key, current)
	local def = P.UpgradeByKey[key]
	if not def or current >= def.max then return nil end

	if key == "overclock" then return t.overclock[current + 1] or 0 end

	local levels = t.upgrades and t.upgrades[key]
	if levels and levels[current + 1] then return levels[current + 1] end

	return math.max(1, math.Round(t.price * def.share))
end

 
function P.RechargeCost(t, missing)
	return math.ceil(t.recharge * math.Clamp(missing, 0, 100) / 100)
end

 
function P.RepairCost(t, missing, maxHP)
	if maxHP <= 0 then return 0 end
	return math.ceil(t.repair * math.Clamp(missing / maxHP, 0, 1))
end

 
 
 
 
 
 
 
 
function P.Economy(t, cycle)
	cycle = cycle or P.Cycle()

	local perHour = 3600 / cycle
	local energy = t.drain / 100 * perHour * t.recharge

	local gross0, gross3 = P.Income(t, 0) * perHour, P.Income(t, 3) * perHour
	local invest = t.price

	for i = 1, 3 do invest = invest + (t.overclock[i] or 0) end

	local gross1, gross2 = P.Income(t, 1) * perHour, P.Income(t, 2) * perHour
	local net0, net3 = gross0 - energy, gross3 - energy

	return {
		gross0 = gross0, gross1 = gross1, gross2 = gross2, gross3 = gross3,
		energy = energy,
		net0 = net0, net1 = gross1 - energy, net2 = gross2 - energy, net3 = net3,
		invest = invest,
		roi = net3 > 0 and invest / net3 or math.huge,
		energyShare0 = gross0 > 0 and energy / gross0 or 0,
		energyShare3 = gross3 > 0 and energy / gross3 or 0,
		 
		fill = P.Income(t, 3) > 0 and t.storage / P.Income(t, 3) * cycle / 60 or math.huge,
		 
		autonomy = t.drain > 0 and 100 / t.drain * cycle / 3600 or math.huge,
	}
end

 
 
 
 
function P.Verdict(eco)
	local C = P.Charter

	if eco.net3 <= 0 then return "danger", "La machine coûte plus qu'elle ne rapporte." end
	if eco.roi < C.roiMin then return "danger", "Amortie en moins de 1,5 h : la perte devient indolore." end
	if eco.roi > C.roiMax then return "warning", "Amortie en plus de 4 h : l'achat décourage." end

	if eco.energyShare3 < C.energyMin or eco.energyShare0 > C.energyMax + 0.02 then
		return "warning", "L'énergie sort de la fourchette de 25 à 35 % du brut."
	end

	return "ok", "Dans les bornes de la charte."
end


-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/sh_config.lua








MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

C.VendorType = "concession"
 
 
C.GarageType = "concession_garage"
C.PRIV_MANAGE = "mrp_concession_manage"

C.MaxPrice = 50000000
 
C.MaxGold = 100000000









 
 
function C.IsGoldLine(line)
	return istable(line) and (tonumber(line.gold) or 0) > 0
end

 
 
function C.GoldOf(line)
	if not C.IsGoldLine(line) then return nil end

	local base = tonumber(line.gold)

	 
	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("prestige", line.class, base) end

	return base
end

C.MaxLevel = 100
C.MaxNameLen = 48
C.MaxCategoryLen = 32
C.MaxExits = 8











C.PaintDefaults = {
	{ name = "Origine",      col = Color(255, 255, 255) },
	{ name = "Noir",         col = Color(22, 22, 24) },
	{ name = "Graphite",     col = Color(70, 72, 78) },
	{ name = "Argent",       col = Color(176, 178, 184) },
	{ name = "Blanc nacré",  col = Color(232, 230, 224) },
	{ name = "Rouge",        col = Color(168, 24, 30) },
	{ name = "Bordeaux",     col = Color(92, 18, 32) },
	{ name = "Orange",       col = Color(222, 108, 32) },
	{ name = "Jaune",        col = Color(232, 182, 24) },
	{ name = "Vert anglais", col = Color(22, 72, 46) },
	{ name = "Bleu",         col = Color(36, 86, 178) },
	{ name = "Bleu nuit",    col = Color(22, 34, 82) },
	{ name = "Sable",        col = Color(192, 172, 132) },
}












local ORIGINE = { index = 1, name = "Origine", col = Color(255, 255, 255) }

function C.RebuildPaints()
	local byIndex, list = {}, {}
	local rows = MRP.Settings and MRP.Settings.Get("mrp_concession", "nuancier")

	if not istable(rows) then
		rows = {}
		for n, p in ipairs(C.PaintDefaults) do
			rows[n] = { key = tostring(n), nom = p.name, rouge = p.col.r, vert = p.col.g, bleu = p.col.b, actif = true }
		end
	end

	for _, row in ipairs(rows) do
		local n = math.floor(tonumber(row.key) or 0)

		if n >= 1 and n < C.CUSTOM_PAINT and not byIndex[n] then
			local function byte(v) return math.Clamp(math.floor(tonumber(v) or 255), 0, 255) end
			local name = isstring(row.nom) and string.Trim(row.nom) ~= "" and string.Trim(row.nom) or ("Couleur " .. n)

			byIndex[n] = { index = n, name = name, col = Color(byte(row.rouge), byte(row.vert), byte(row.bleu)), offered = row.actif ~= false }
		end
	end

	byIndex[1] = byIndex[1] or table.Copy(ORIGINE)
	byIndex[1].offered = true

	for n, p in SortedPairs(byIndex) do
		if p.offered then list[#list + 1] = p end
	end

	C.PaintByIndex = byIndex
	C.Paints = list
end

hook.Add("MRP.SettingChanged", "mrp_concession.Nuancier", function(addon, key)
	if addon == "mrp_concession" and (key == nil or key == "nuancier") then C.RebuildPaints() end
end)
hook.Add("MRP.SettingsSynced", "mrp_concession.Nuancier", function() C.RebuildPaints() end)
hook.Add("MRP.SettingsLoaded", "mrp_concession.Nuancier", function() C.RebuildPaints() end)











C.CUSTOM_PAINT = 16777216

local function hex(r, g, b) return string.format("#%02X%02X%02X", r, g, b) end

C.Hex = hex

 
function C.CustomPaint(r, g, b)
	local function byte(v) return math.Clamp(math.floor(tonumber(v) or 0), 0, 255) end

	return C.CUSTOM_PAINT + byte(r) * 65536 + byte(g) * 256 + byte(b)
end

 
function C.IsCustomPaint(index)
	index = tonumber(index)

	return index ~= nil and index >= C.CUSTOM_PAINT and index < C.CUSTOM_PAINT * 2
end

function C.Paint(index)
	index = tonumber(index)
	if not index then return nil end

	index = math.floor(index)

	if C.IsCustomPaint(index) then
		local v = index - C.CUSTOM_PAINT
		local r, g, b = math.floor(v / 65536), math.floor(v / 256) % 256, v % 256

		return { name = "Personnalisée " .. hex(r, g, b), col = Color(r, g, b), custom = true, hex = hex(r, g, b) }
	end

	if not C.PaintByIndex then C.RebuildPaints() end

	return C.PaintByIndex[index]
end

 
 
function C.PaintOffered(index)
	local p = C.Paint(index)

	return p ~= nil and (p.custom or p.offered ~= false)
end

 
function C.PaintSlot(index)
	for i, p in ipairs(C.Paints) do
		if p.index == index then return i end
	end

	return 1
end

C.RebuildPaints()






function C.DriveLabel(pd)
	pd = tonumber(pd)
	if not pd then return nil end

	if pd >= 0.9 then return "Traction" end
	if pd <= -0.9 then return "Propulsion" end

	return "Intégrale"
end

C.TypeLabels = {
	[1] = "Voiture",
	[2] = "Moto",
	[3] = "Hélicoptère",
	[4] = "Avion",
	[6] = "Bateau",
}







C.Gauges = {
	{ key = "vmax",    label = "Vitesse max",     unit = " km/h", better = "high", fmt = "%d" },
	{ key = "t100",    label = "0 à 100 km/h",    unit = " s",    better = "low",  fmt = "%.1f" },
	{ key = "brake",   label = "Freinage 100-0",  unit = " m",    better = "low",  fmt = "%.1f" },
	{ key = "lateral", label = "Tenue de route",  unit = " g",    better = "high", fmt = "%.2f" },
}

function C.FormatGauge(def, value)
	if not isnumber(value) then return "-" end

	return (def.fmt):format(value) .. def.unit
end


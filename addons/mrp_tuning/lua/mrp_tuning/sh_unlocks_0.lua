-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_unlocks.lua

































































































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.UnlockPackRatio = 0.7
T.UnlockKeyMax = 48       
T.UnlockMaxPerPlayer = 256  
T.SmokeRainbowDefault = 10000

local UG = (MRP_Gold and MRP_Gold.UG) or 1000000
local SHOP_WHERE = "dans la Boutique (Échap > Boutique en jeu)"

 
 
 

 
 
local GROUP_GOLD = { camo = 1.5, tech = 1.5, wild = 2, livery = 2, art = 1.5 }

T.Unlocks = {
	{ id = "chrome", kind = "family", family = "h", name = "Finition Chrome", what = "Finition Chrome",
		icon = "sparkle", gold = 2,
		help = "Un miroir : la carrosserie reflète le décor." },
	{ id = "chameleon", kind = "family", family = "k", name = "Finition Caméléon", what = "Finition Caméléon",
		icon = "palette", gold = 2.5,
		help = "Deux couleurs : l'une de face, l'autre quand la carrosserie fuit le regard." },
}










T.PatternsFree = true

for _, g in ipairs(T.PatternsFree and {} or T.PatternGroups or {}) do
	local n = 0

	for _, p in ipairs(T.Patterns or {}) do
		if p.group == g.id and p.premium then n = n + 1 end
	end

	if n > 0 then
		T.Unlocks[#T.Unlocks + 1] = {
			id = "motifs_" .. g.id, kind = "patterns", group = g.id,
			name = "Motifs premium : " .. g.name, what = "Motif premium (" .. g.name .. ")",
			icon = "palette", gold = GROUP_GOLD[g.id] or (n > 1 and 2 or 1.5),
			help = ("%d motif%s premium du groupe « %s »."):format(n, n > 1 and "s" or "", g.name),
		}
	end
end

if not T.PatternsFree then
	T.Unlocks[#T.Unlocks + 1] = {
		id = "motifs_tout", kind = "pack", name = "Tous les motifs premium", what = "Motif premium",
		icon = "star", gold = 0,
		help = "Tous les groupes de motifs premium d'un coup, environ 30 % moins cher que la somme des groupes.",
	}
end

T.Unlocks[#T.Unlocks + 1] = {
	id = "smoke_rainbow", kind = "smoke", name = "Fumée multicolore", what = "Fumée multicolore",
	 
	 
	icon = "sparkle", gold = 0.35,
	help = "Une fumée de pneus qui passe par toutes les couleurs.",
}

T.UnlockByID = {}
T.UnlockPack = nil

local byFamily, byGroup = {}, {}

for i, c in ipairs(T.Unlocks) do
	c.order = i
	T.UnlockByID[c.id] = c

	if c.kind == "family" then byFamily[c.family] = c.id end
	if c.kind == "patterns" then byGroup[c.group] = c.id end
	if c.kind == "pack" then T.UnlockPack = c.id end
end

 
function T.UnlockGroups()
	local out = {}

	for _, c in ipairs(T.Unlocks) do
		if c.kind == "patterns" then out[#out + 1] = c end
	end

	return out
end

 
 
 

function T.UnlockOf(key)
	if not isstring(key) then return nil end

	key = string.lower(key)

	if key == T.SmokeRainbowCode then return "smoke_rainbow" end
	if byFamily[key] then return byFamily[key] end

	local p = T.PatternByID and T.PatternByID[key]
	if p and p.premium then return byGroup[p.group] end

	return nil
end

function T.UnlockOfCode(layerID, code)
	local spec = T.ParsePaint(layerID, code)
	if not spec then return nil end

	if spec.family then return T.UnlockOf(spec.family) end
	if spec.pattern then return T.UnlockOf(spec.pattern) end
	if spec.rainbow then return "smoke_rainbow" end

	return nil
end

 
 
 
 
local CHAMELEON_SAMPLES = {
	{ "7a2bd1", "1fb4be" }, { "c4141a", "e6be20" }, { "16462e", "6fb2e3" },
	{ "e0287d", "f07f13" }, { "1c2f4f", "6cbf3a" }, { "f4f4f2", "9d8ac7" },
}

T.ChameleonSamples = CHAMELEON_SAMPLES

function T.UnlockItems(id)
	local c = T.UnlockByID[id]
	if not c then return {} end

	local out = {}

	if c.kind == "family" then
		local fam = T.PaintFamilyByID[c.family]

		if fam and fam.two then
			for _, pair in ipairs(CHAMELEON_SAMPLES) do
				local code = c.family .. pair[1] .. pair[2]
				out[#out + 1] = { layer = "primary", code = code, name = T.PaintName("primary", code) }
			end
		elseif fam then
			for _, col in ipairs(T[fam.palette or ""] or {}) do
				out[#out + 1] = { layer = "primary", code = c.family .. col[2], name = col[1] }
			end
		end
	elseif c.kind == "patterns" or c.kind == "pack" then
		for _, p in ipairs(T.Patterns) do
			if p.premium and (c.kind == "pack" or p.group == c.group) then
				out[#out + 1] = { layer = "pattern", code = "q" .. p.id, name = p.name }
			end
		end
	elseif c.kind == "smoke" then
		out[1] = { layer = "smoke", code = T.SmokeRainbowCode, name = T.SmokeRainbowName }
	end

	return out
end

 
 
 

local function toUG(g)
	return math.max(0, math.floor((tonumber(g) or 0) * UG + 0.5))
end

 
local function roundUG(ug)
	local step = UG / 100

	return math.ceil(ug / step - 1e-9) * step
end
















local basePrice

 
local function groupsSum()
	local sum = 0

	for _, c in ipairs(T.UnlockGroups()) do sum = sum + basePrice(c.id) end

	return sum
end

basePrice = function(id)
	local c = T.UnlockByID[id]
	if not c then return 0 end

	if c.kind == "pack" then
		 
		local g = T.RowValue("finitions_gold", id, "gold") or 0
		if g > 0 then return toUG(math.Clamp(g, 0.1, 100)) end

		return roundUG(groupsSum() * T.UnlockPackRatio)
	end

	return toUG(math.Clamp(T.RowValue("finitions_gold", id, "gold") or c.gold, 0.1, 100))
end

 
function T.UnlockBasePrice(id)
	return basePrice(id)
end

 
 
 
 
function T.UnlockPrice(id)
	local base = basePrice(id)
	if base <= 0 then return 0 end

	 
	if MRP_Shop and MRP_Shop.GoldPrice then return MRP_Shop.GoldPrice("tuning_unlocks", id, base) end

	return base
end

 
 
 
 
function T.UnlockPriceFor(ply, id)
	local c = T.UnlockByID[id]
	if not c then return 0 end

	local full = T.UnlockPrice(id)
	if full == nil then return nil end
	if c.kind ~= "pack" or not IsValid(ply) then return full end

	local set = T.UnlockSetOf(ply)
	if set[id] then return 0 end

	local sum, missing = 0, 0

	for _, g in ipairs(T.UnlockGroups()) do
		local p = basePrice(g.id)

		sum = sum + p
		if not set[g.id] then missing = missing + p end
	end

	if sum <= 0 or missing >= sum then return full end
	if missing <= 0 then return 0 end

	return math.max(UG / 100, roundUG(full * missing / sum))
end

 
 
 
function T.SmokeRainbowPrice()
	return 0
end

 
 
 

 
function T.UnlockKeyValid(key)
	return isstring(key) and #key >= 1 and #key <= T.UnlockKeyMax
		and string.match(key, "^[%w_:%-]+$") ~= nil
end

 
T.ClientUnlockSets = T.ClientUnlockSets or {}

 
 
 
function T.UnlockSetOf(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return {} end

	if SERVER then return T.ServerUnlockSet and T.ServerUnlockSet(ply) or {} end

	return T.ClientUnlockSets[ply:UserID()] or {}
end

function T.UnlocksReady(ply)
	if SERVER then return T.ServerUnlocksReady and T.ServerUnlocksReady(ply) or false end

	return IsValid(ply) and T.ClientUnlockSets[ply:UserID()] ~= nil
end

function T.HasUnlock(ply, key)
	if not T.UnlockKeyValid(key) then return false end

	local set = T.UnlockSetOf(ply)
	if set[key] then return true end

	 
	local c = T.UnlockByID[key]
	if not c then return false end

	 
	 
	if c.kind == "patterns" then return T.UnlockPack ~= nil and set[T.UnlockPack] == true end

	if c.kind == "pack" then
		local groups = T.UnlockGroups()
		if #groups == 0 then return false end

		for _, g in ipairs(groups) do
			if not set[g.id] then return false end
		end

		return true
	end

	return false
end

function T.UnlockWhy(id, layerID, code)
	local c = T.UnlockByID[id]
	if not c then return "Finition à débloquer " .. SHOP_WHERE end

	 
	 
	local spec = layerID and code and T.ParsePaint(layerID, code)

	if spec and spec.pattern and T.PatternByID[spec.pattern] then
		return ("Motif %s à débloquer (%s) %s"):format(T.PatternByID[spec.pattern].name, c.name, SHOP_WHERE)
	end

	return ("%s à débloquer %s"):format(c.what, SHOP_WHERE)
end

function T.UnlockAllowed(ply, layerID, code)
	local id = T.UnlockOfCode(layerID, code)
	if not id then return true end

	if T.HasUnlock(ply, id) then return true end

	return false, T.UnlockWhy(id, layerID, code), id
end

 
 
 

if T.RegisterUnlockSettings then T.RegisterUnlockSettings(T.Unlocks) end

if SERVER then return end

 
 
 

function T.ClientUnlocks() return T.UnlockSetOf(LocalPlayer()) end
function T.ClientHasUnlock(id) return T.HasUnlock(LocalPlayer(), id) end

 
 
 
 
net.Receive("mrp_tuning.Unlocks", function()
	local uid = net.ReadUInt(16)
	local n = math.min(net.ReadUInt(9), T.UnlockMaxPerPlayer)
	local set = {}

	for _ = 1, n do
		local key = MRP.Net.ReadString(T.UnlockKeyMax)
		if T.UnlockKeyValid(key) then set[key] = true end
	end

	local old = T.ClientUnlockSets[uid]
	T.ClientUnlockSets[uid] = set

	if not old then return end

	local ply = Player(uid)
	if not IsValid(ply) then return end

	for key in pairs(set) do
		if not old[key] then hook.Run("MRP_Tuning.UnlockChanged", ply, key, true) end
	end

	for key in pairs(old) do
		if not set[key] then hook.Run("MRP_Tuning.UnlockChanged", ply, key, false) end
	end
end)

 
 
gameevent.Listen("player_disconnect")
hook.Add("player_disconnect", "mrp_tuning.unlocks", function(data)
	if data and data.userid then T.ClientUnlockSets[data.userid] = nil end
end)

 
function T.UnlockAdminOpen()
	net.Start("mrp_tuning.UnlockAdmin")
		net.WriteUInt(1, 2)
	net.SendToServer()
end

local function adminToggle(row)
	local choices = {}

	for _, c in ipairs(T.Unlocks) do
		local has = row.have and row.have[c.id] == true

		choices[#choices + 1] = {
			label = has and (c.name .. " - débloquée, retirer") or (c.name .. " - offrir"),
			data = { id = c.id, grant = not has },
			icon = has and "trash" or "check",
		}
	end

	MRP.Choose(("Catégories de %s"):format(tostring(row.name or "?")), choices, function(_, _, data)
		if not istable(data) then return end

		net.Start("mrp_tuning.UnlockAdmin")
			net.WriteUInt(2, 2)
			net.WriteUInt(math.Clamp(tonumber(row.uid) or 0, 0, 65535), 16)
			MRP.Net.WriteString(data.id, 32)
			net.WriteBool(data.grant == true)
		net.SendToServer()
	end, { subtitle = "Offerte sans Gold, ou retirée. Ce qui est posé sur ses voitures reste." })
end

net.Receive("mrp_tuning.UnlockAdmin", function()
	local list = MRP.Net.ReadTable()
	if not istable(list) or #list == 0 then return end

	local choices = {}

	for _, row in ipairs(list) do
		local n = table.Count(istable(row.have) and row.have or {})

		choices[#choices + 1] = {
			label = ("%s - %d catégorie%s"):format(tostring(row.name or "?"), n, n > 1 and "s" or ""),
			data = row,
			icon = "user",
		}
	end

	MRP.Choose("Débloquer ou retirer une catégorie à…", choices, function(_, _, row)
		if istable(row) then adminToggle(row) end
	end, { subtitle = "Les joueurs connectés." })
end)


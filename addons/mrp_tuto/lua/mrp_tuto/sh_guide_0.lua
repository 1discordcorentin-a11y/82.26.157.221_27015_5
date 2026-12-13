-- oink.industries
-- lua source: addons/mrp_tuto/lua/mrp_tuto/sh_guide.lua


























MRP_Tuto = MRP_Tuto or {}

local CFG = MRP_Tuto.Config

CFG.MaxGuides     = CFG.MaxGuides or 6
CFG.MaxGuideSteps = CFG.MaxGuideSteps or 12
CFG.MaxGuideTitle = CFG.MaxGuideTitle or 60
CFG.MaxGuideText  = CFG.MaxGuideText or 240
CFG.NearRadius    = CFG.NearRadius or 4       

 
MRP_Tuto.UnitsPerMetre = 1 / 0.01905

 
 
 
 
 
 
 
 

MRP_Tuto.OwnVerbs = {
	{ id = "tuto.near",   label = "Arriver près de la cible" },
	{ id = "tuto.use",    label = "Utiliser la cible (touche {touche:+use})" },
	{ id = "tuto.ui",     label = "Ouvrir l'écran indiqué" },
	{ id = "tuto.manual", label = "Le joueur clique sur « C'est fait »" },
}

local OWN = {}

for _, v in ipairs(MRP_Tuto.OwnVerbs) do OWN[v.id] = v end

 
function MRP_Tuto.IsOwnVerb(id)
	return OWN[id] ~= nil
end

 
 
 
function MRP_Tuto.GuideVerbs()
	local out = {}

	for _, v in ipairs(MRP_Tuto.OwnVerbs) do out[#out + 1] = v end

	if MRP_Quests and MRP_Quests.Verbs then
		for _, id in ipairs(MRP_Quests.VerbOrder or {}) do
			local def = MRP_Quests.Verbs[id]

			if def then
				out[#out + 1] = { id = id, label = def.label or id, quest = def }
			end
		end
	end

	return out
end

 
function MRP_Tuto.KnownVerb(id)
	if OWN[id] then return true end

	return MRP_Quests ~= nil and MRP_Quests.Verbs ~= nil and MRP_Quests.Verbs[id] ~= nil
end

 
 
 
 
function MRP_Tuto.FilterKey(verb)
	local def = MRP_Quests and MRP_Quests.Verbs and MRP_Quests.Verbs[verb]
	local tag = def and def.tags and def.tags[1]

	return tag and tag.key or nil, tag
end

 
 
 
 
 
 
 
 
 
 

MRP_Tuto.TargetKinds = {
	{ id = "none",   label = "Aucune" },
	{ id = "vendor", label = "PNJ vendeur (par son type)" },
	{ id = "class",  label = "Entité (par sa classe)" },
	{ id = "pos",    label = "Position posée" },
	{ id = "f4",     label = "Menu {touche:gm_showspare2} (onglet, métier, article)" },
}

local KINDS = {}

for _, k in ipairs(MRP_Tuto.TargetKinds) do KINDS[k.id] = true end

 
function MRP_Tuto.ParsePos(value)
	if not isstring(value) then return nil end

	local x, y, z = string.match(value, "^(%-?[%d%.]+) (%-?[%d%.]+) (%-?[%d%.]+)$")

	x, y, z = tonumber(x), tonumber(y), tonumber(z)

	if not x or not y or not z then return nil end
	if math.abs(x) > 65536 or math.abs(y) > 65536 or math.abs(z) > 65536 then return nil end

	return Vector(x, y, z)
end

 
function MRP_Tuto.FormatPos(vec)
	return ("%d %d %d"):format(math.Round(vec.x), math.Round(vec.y), math.Round(vec.z))
end

 
 
 
local function ownerOf(ent)
	if ent.CPPIGetOwner then
		local owner = ent:CPPIGetOwner()

		if IsValid(owner) then return owner end
	end

	if ent.Getowning_ent then
		local owner = ent:Getowning_ent()

		if IsValid(owner) then return owner end
	end

	return nil
end

local function nearestOf(list, from, accept)
	local best, bestDist = nil, math.huge

	for _, ent in ipairs(list) do
		if IsValid(ent) and (not accept or accept(ent)) then
			local d = from:DistToSqr(ent:GetPos())

			if d < bestDist then best, bestDist = ent, d end
		end
	end

	return best
end

















local function servesOf(ply, ent)
	return hook.Run("MRP.Serves", ply, ent)
end

 
 
 
 
local function bestOf(ply, list, accept)
	local from = ply:GetPos()
	local ours, open = {}, {}
	local all = {}

	for _, e in ipairs(list) do
		if IsValid(e) and (not accept or accept(e)) then
			all[#all + 1] = e

			local verdict = servesOf(ply, e)

			if verdict == true then ours[#ours + 1] = e
			elseif verdict == nil then open[#open + 1] = e end
		end
	end

	return nearestOf(ours, from) or nearestOf(open, from) or nearestOf(all, from)
end

 
 
 
 
 
 
 
 
 
function MRP_Tuto.FindTarget(ply, target)
	if not istable(target) or not IsValid(ply) then return nil, nil end

	local kind, value = target.kind, target.value

	if kind == "pos" then
		return nil, MRP_Tuto.ParsePos(value)
	end

	local ent

	if kind == "vendor" and isstring(value) and value ~= "" then
		ent = bestOf(ply, ents.FindByClass("mrp_vendor_npc"), function(e)
			return e.GetVendorType and e:GetVendorType() == value
		end)
	elseif kind == "class" and isstring(value) and value ~= "" then
		ent = bestOf(ply, ents.FindByClass(value), target.own and function(e)
			return ownerOf(e) == ply
		end or nil)
	end

	if not IsValid(ent) then return nil, nil end

	return ent, ent:GetPos() + Vector(0, 0, ent:OBBMaxs().z)
end

 
function MRP_Tuto.IsTarget(ply, target, ent)
	if not istable(target) or not IsValid(ent) then return false end

	if target.kind == "vendor" then
		if ent:GetClass() ~= "mrp_vendor_npc" or not ent.GetVendorType
			or ent:GetVendorType() ~= target.value then
			return false
		end
	elseif target.kind == "class" then
		if ent:GetClass() ~= target.value then return false end
		if target.own and ownerOf(ent) ~= ply then return false end
	else
		return false
	end

	 
	 
	if servesOf(ply, ent) == false then
		return (MRP_Tuto.FindTarget(ply, target)) == ent
	end

	return true
end

 
 
 
 
function MRP_Tuto.F4Anchor(value)
	if not isstring(value) or value == "" then return "f4" end

	return "f4.item:" .. value
end

 
 
 
 
 
 

local function slug(text)
	text = string.lower(isstring(text) and text or "")
	text = string.gsub(text, "[^%w_]", "_")
	text = string.gsub(text, "_+", "_")

	return string.sub(string.Trim(text, "_"), 1, 32)
end

local function cleanValue(value)
	if not isstring(value) then return "" end

	value = string.Trim(value)

	 
	if not string.match(value, "^[%w_%.%-:%s]*$") then return "" end

	return string.sub(value, 1, 96)
end

local function cleanTarget(raw)
	if not istable(raw) or not KINDS[raw.kind] or raw.kind == "none" then return nil end

	local value = cleanValue(raw.value)

	if raw.kind == "pos" and not MRP_Tuto.ParsePos(value) then return nil end
	if (raw.kind == "vendor" or raw.kind == "class") and value == "" then return nil end

	return { kind = raw.kind, value = value, own = raw.own == true or nil }
end

local function cleanStep(raw)
	if not istable(raw) then return nil end

	local verb = isstring(raw.verb) and raw.verb or "tuto.manual"

	if not MRP_Tuto.KnownVerb(verb) then verb = "tuto.manual" end

	local target = cleanTarget(raw.target)

	 
	 
	if (verb == "tuto.near" or verb == "tuto.use") and not (target and target.kind ~= "f4") then
		verb = "tuto.manual"
	end

	if verb == "tuto.ui" and not (target and target.kind == "f4") then
		verb = "tuto.manual"
	end

	if verb == "tuto.use" and target and target.kind == "pos" then
		verb = "tuto.near"
	end

	local filter = cleanValue(raw.filter)

	return {
		title  = MRP.Clean(raw.title, CFG.MaxGuideTitle),
		text   = MRP.Clean(raw.text, CFG.MaxGuideText),
		verb   = verb,
		filter = filter ~= "" and string.lower(filter) or nil,
		target = target,
		radius = raw.radius and math.Clamp(math.floor(tonumber(raw.radius) or CFG.NearRadius), 1, 60) or nil,
	}
end

 
 
 
 
function MRP_Tuto.SanitizeGuides(list)
	local out, used = {}, {}

	for _, raw in ipairs(istable(list) and list or {}) do
		if #out >= CFG.MaxGuides then break end

		if istable(raw) then
			local title = MRP.Clean(raw.title, CFG.MaxGuideTitle)
			local id = slug(raw.id ~= "" and raw.id or title)

			if id == "" then id = "parcours" end

			local base, n = id, 1

			while used[id] do
				n = n + 1
				id = base .. "_" .. n
			end

			used[id] = true

			local steps = {}

			for _, s in ipairs(istable(raw.steps) and raw.steps or {}) do
				if #steps >= CFG.MaxGuideSteps then break end

				local step = cleanStep(s)

				if step then steps[#steps + 1] = step end
			end

			local icon = isstring(raw.icon) and string.match(raw.icon, "^[%w_]+$") or nil

			out[#out + 1] = {
				id    = id,
				title = title ~= "" and title or "Parcours",
				desc  = MRP.Clean(raw.desc, CFG.MaxGuideText),
				icon  = icon and string.sub(icon, 1, 32) or nil,
				steps = steps,
			}
		end
	end

	return out
end

 
function MRP_Tuto.FindGuide(entry, id)
	for index, guide in ipairs(entry and entry.guides or {}) do
		if guide.id == id then return guide, index end
	end

	return nil
end


-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_holdup/sh_rules.lua















MRP_Holdup = MRP_Holdup or {}

local CFG = MRP_Holdup.Config

 
 
 

 
local function cleanFamily(family, fallback)
	local out = {
		mode = "whitelist",
		classes = {},
	}

	if not istable(family) then family = fallback or {} end

	if family.mode == "blacklist" then out.mode = "blacklist" end

	local seen = {}

	for _, row in ipairs(family.classes or {}) do
		if #out.classes >= CFG.MaxRules then break end

		local class

		 
		 
		 
		if istable(row) then
			class = MRP_Holdup.CleanClass(row.class)
		elseif isstring(row) then
			class = MRP_Holdup.CleanClass(row)
		end

		if class and class ~= "" and not seen[class] then
			seen[class] = true

			local label = istable(row) and MRP_Holdup.CleanText(row.label, CFG.MaxName) or ""

			out.classes[#out.classes + 1] = {
				class = class,
				label = label ~= "" and label or class,
			}
		end
	end

	return out
end

 
 
 
function MRP_Holdup.CleanRules(payload)
	if not istable(payload) then payload = {} end

	local out = {}

	for _, fam in ipairs(MRP_Holdup.Families) do
		out[fam.id] = cleanFamily(payload[fam.id], MRP_Holdup.DefaultRules[fam.id])
	end

	return out
end

 
 
 

 
function MRP_Holdup.Rules()
	local rules = MRP.Sync and MRP.Sync.Get(MRP_Holdup.SyncKey)

	if istable(rules) then
		local complete = true

		for _, fam in ipairs(MRP_Holdup.Families) do
			if not istable(rules[fam.id]) then complete = false break end
		end

		if complete then return rules end
	end

	 
	return MRP_Holdup.CleanRules(MRP_Holdup.DefaultRules)
end

 
 
 

 
 
 
 
 
function MRP_Holdup.ClassIn(id, class)
	class = MRP_Holdup.CleanClass(class)

	if class == "" then return false end

	local family = MRP_Holdup.Rules()[id]

	if not istable(family) then return false end

	local listed = false

	for _, row in ipairs(family.classes) do
		if row.class == class then
			listed = true
			break
		end
	end

	if family.mode == "blacklist" then return not listed end

	return listed
end











local triggerMemo, memoRules, memoSurrender, memoKeep, memoKept, memoSurrFn = {}

local function isTrigger(class)
	 
	 
	 
	if MRP_Holdup.HardKept(class) then return false end

	return MRP_Holdup.ClassIn("trigger", class)
end

 
 
function MRP_Holdup.IsTrigger(class)
	if not isstring(class) then return false end    

	local rules = MRP.Sync and MRP.Sync.Get(MRP_Holdup.SyncKey)
	local surrender = MRP.Settings and MRP.Settings.Get("mrp_holdup", "surrender_class")
	local keep, kept, surrFn = MRP_Holdup.HardKeep, MRP_Holdup.HardKept, MRP_Holdup.SurrenderClass

	if rules ~= memoRules or surrender ~= memoSurrender or keep ~= memoKeep or kept ~= memoKept or surrFn ~= memoSurrFn then
		triggerMemo = {}
		memoRules, memoSurrender, memoKeep, memoKept, memoSurrFn = rules, surrender, keep, kept, surrFn
	end

	local v = triggerMemo[class]

	if v == nil then
		v = isTrigger(class) == true
		triggerMemo[class] = v
	end

	return v
end

 
 
 
 
 
 
 
function MRP_Holdup.IsConfiscable(class)
	if MRP_Holdup.HardKept(class) then return false end

	return MRP_Holdup.ClassIn("confiscate", class) or MRP_Holdup.ClassIn("comms", class)
end


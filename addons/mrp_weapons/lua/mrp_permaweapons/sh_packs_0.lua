-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_permaweapons/sh_packs.lua



















MRP_Perma = MRP_Perma or {}

local P = MRP_Perma
local CFG = P.Config

 
 
 

 
 
 
function P.CleanID(raw)
	if not isstring(raw) then return nil end

	local id = string.lower(string.Trim(raw))

	if id == "" or #id > CFG.MaxIDLength then return nil end
	if not string.match(id, "^[a-z0-9_]+$") then return nil end

	return id
end

 
 
 
 
 
 
 
 
 
 
 
 
function P.SID64(raw)
	if not isstring(raw) then return nil end

	local text = string.upper(string.Trim(raw))

	if string.match(text, "^7656119%d%d%d%d%d%d%d%d%d%d$") then return text end

	local legacy = string.match(text, "^(STEAM_[0-5]:[01]:%d+)$")

	if not legacy then
		local account = tonumber(string.match(text, "^%[U:1:(%d+)%]$"))

		if account and account < 2 ^ 32 then
			legacy = ("STEAM_0:%d:%d"):format(account % 2, math.floor(account / 2))
		end
	end

	if not legacy then return nil end

	local out = util.SteamIDTo64(legacy)

	if not isstring(out) or not string.match(out, "^7656119%d+$") then return nil end

	return out
end

 
 
 

 
function P.ClassExists(class)
	if not isstring(class) or class == "" then return false end
	if CFG.EngineWeapons[class] then return true end

	return weapons.GetStored(class) ~= nil
end

 
function P.ClassName(class)
	if CFG.EngineWeapons[class] then return CFG.EngineWeapons[class] end

	local info = MRP.Weapon and MRP.Weapon.Info(class)

	if info and isstring(info.name) and info.name ~= "" then
		 
		if CLIENT and string.sub(info.name, 1, 1) == "#" then
			return language.GetPhrase(string.sub(info.name, 2))
		end

		return info.name
	end

	return class
end

 
function P.IsTFAClass(class)
	return MRP.Weapon ~= nil and #MRP.Weapon.Slots(class) > 0
end

 
 
 
function P.ClassUsable(class)
	if not isstring(class) or class == "" or #class > CFG.MaxClass then
		return false, "classe invalide"
	end

	if CFG.Forbidden[class] then return false, "outil interdit dans un pack" end
	if not P.ClassExists(class) then return false, "arme absente du serveur" end

	return true
end

 
 
 

 
 
 
 
 
 
 
 
 
function P.CleanPack(raw)
	if not istable(raw) then return nil, "pack illisible" end

	local id = P.CleanID(raw.id)
	if not id then return nil, "identifiant invalide (a-z, 0-9, _)" end

	local name = MRP.CleanLine(raw.name, CFG.MaxName)
	if name == "" then return nil, "nom vide" end

	if not istable(raw.items) or #raw.items == 0 then
		return nil, "le pack ne contient aucune arme"
	end

	if #raw.items > CFG.MaxItems then
		return nil, ("au plus %d armes par pack"):format(CFG.MaxItems)
	end

	local items, seen = {}, {}

	for _, item in ipairs(raw.items) do
		if not istable(item) then return nil, "arme illisible" end

		local class = isstring(item.class) and string.lower(string.Trim(item.class)) or ""
		local ok, why = P.ClassUsable(class)

		if not ok then return nil, class .. " : " .. why end
		if seen[class] then return nil, class .. " : présente deux fois" end

		seen[class] = true

		local atts = {}

		for _, att in ipairs(istable(item.atts) and item.atts or {}) do
			if isstring(att) and att ~= "" then atts[#atts + 1] = att end
		end

		if #atts > CFG.MaxAtts then
			return nil, ("%s : au plus %d accessoires"):format(class, CFG.MaxAtts)
		end

		if #atts > 0 and not P.IsTFAClass(class) then
			return nil, class .. " : cette arme n'accepte pas d'accessoires"
		end

		if #atts > 0 then
			 
			local valid, reason = MRP.Weapon.Validate(class, atts)

			if not valid then return nil, class .. " : " .. (reason or "accessoires refusés") end
		end

		table.sort(atts)

		items[#items + 1] = { class = class, atts = atts }
	end

	return { id = id, name = name, items = items }
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
function P.Resolve(packIDs, catalog)
	local out = {}

	for id in pairs(packIDs or {}) do
		local pack = catalog[id]

		if pack then
			for _, item in ipairs(pack.items) do
				local cur = out[item.class]

				local better = not cur
					or #item.atts > #cur.atts
					or (#item.atts == #cur.atts and id < cur.pack)

				if better then
					out[item.class] = { atts = item.atts, pack = id }
				end
			end
		end
	end

	return out
end

 
 
 
 
 
 
function P.IsPerma(wep)
	return IsValid(wep) and wep:GetNW2Bool("MRPPerma", false) == true
end


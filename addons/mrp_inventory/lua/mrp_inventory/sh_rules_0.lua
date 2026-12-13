-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/sh_rules.lua
























MRP_Inventory = MRP_Inventory or {}

 
 
 

MRP_Inventory.WeaponsKey  = "weapons_refused"
MRP_Inventory.EntitiesKey = "entities_allowed"

 
local function compile(rows)
	local out = { exact = {}, patterns = {} }

	for _, row in ipairs(istable(rows) and rows or {}) do
		local key = istable(row) and isstring(row.key) and string.lower(string.Trim(row.key)) or ""
		key = string.gsub(key, "[^%w_%-%*]", "")

		if key ~= "" and key ~= "*" then
			if string.find(key, "*", 1, true) then
				 
				out.patterns[#out.patterns + 1] = "^" .. string.PatternSafe(key):gsub("%%%*", ".*") .. "$"
			else
				out.exact[key] = true
			end
		end
	end

	return out
end

 
 
local cache = {}

local function list(key)
	local raw = MRP.Settings.Get("mrp_inventory", key)
	local c = cache[key]

	if not c or c.raw ~= raw then
		c = { raw = raw, set = compile(raw) }
		cache[key] = c
	end

	return c.set
end

local function listed(set, class)
	if set.exact[class] then return true end

	for _, pat in ipairs(set.patterns) do
		if string.find(class, pat) then return true end
	end

	return false
end

 
function MRP_Inventory.WeaponRefused(class)
	return listed(list(MRP_Inventory.WeaponsKey), MRP_Inventory.CleanClass(class))
end










MRP_Inventory.ValidatedKey = "weapons_validated"

function MRP_Inventory.WeaponPending(class)
	if not MRP.Settings.Get("mrp_inventory", "weapons_validate_new") then return false end
	if not MRP.Settings.Get("mrp_inventory", "weapons_seeded") then return false end

	class = MRP_Inventory.CleanClass(class)
	if class == "" or not weapons.GetStored(class) then return false end

	return not listed(list(MRP_Inventory.ValidatedKey), class)
end

 
function MRP_Inventory.PendingWeapons()
	local out = {}

	for _, w in ipairs(weapons.GetList()) do
		local class = istable(w) and isstring(w.ClassName) and MRP_Inventory.CleanClass(w.ClassName) or ""

		if class ~= "" and not MRP_Inventory.HardBlocked(class) and not MRP_Inventory.IsJobTool(class)
			and not MRP_Inventory.WeaponRefused(class) and MRP_Inventory.WeaponPending(class) then
			local name = isstring(w.PrintName) and w.PrintName ~= "" and not string.StartWith(w.PrintName, "#") and w.PrintName or class
			out[#out + 1] = { class = class, name = name }
		end
	end

	table.sort(out, function(a, b) return string.lower(a.name) < string.lower(b.name) end)

	return out
end

 
function MRP_Inventory.EntityListed(class)
	return listed(list(MRP_Inventory.EntitiesKey), MRP_Inventory.CleanClass(class))
end

 
 
 

 
 
 
 
 
 
function MRP_Inventory.ClassAllowed(kind, class)
	class = MRP_Inventory.CleanClass(class)

	if class == "" then return false, "Objet inconnu." end

	 
	if MRP_Inventory.HardBlocked(class) then
		return false, "Cet objet ne peut jamais être rangé."
	end

	 
	 
	 
	 
	local denied = hook.Run("MRP.Inventory.DenyClass", kind, class)
	if denied then
		return false, isstring(denied) and denied or "Cet objet ne se range pas."
	end

	if kind == "weapon" then
		 
		if MRP_Inventory.IsJobTool(class) then
			return false, MRP_Inventory.JobToolReason
		end

		if MRP_Inventory.WeaponRefused(class) then
			return false, "Cette arme ne se range pas."
		end

		if MRP_Inventory.WeaponPending(class) then
			return false, "Arme nouvelle : l'équipe ne l'a pas encore autorisée dans le sac."
		end

		return true
	end

	if MRP_Inventory.EntityListed(class) then return true end

	 
	 
	 
	 
	if hook.Run("MRP.Inventory.AllowClass", kind, class) == true then return true end

	return false, "Cet objet ne se range pas."
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.JobIssued(ply, wep)
	if not IsValid(wep) then return false end
	if wep:GetNW2Bool("MRPJobIssued", false) then return true end

	if not IsValid(ply) or wep:GetOwner() ~= ply or not ply.getJobTable then return false end

	local job = ply:getJobTable()
	local list = istable(job) and job.weapons
	if not istable(list) then return false end

	local class = wep:GetClass()

	for _, c in ipairs(list) do
		if c == class then return true end
	end

	return false
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Inventory.JobToolsKey = "mrp_inventory.jobtools"

MRP_Inventory.JobToolReason = "Outil de métier : votre métier vous le rend à chaque prise de poste, il ne se range pas."

 
function MRP_Inventory.JobTools()
	if SERVER then
		return MRP_Inventory.JobToolSet
			or (MRP_Inventory.RefreshJobTools and MRP_Inventory.RefreshJobTools())
			or {}
	end

	local set = MRP.Sync and MRP.Sync.Get(MRP_Inventory.JobToolsKey)

	return istable(set) and set or {}
end

 
function MRP_Inventory.IsJobTool(class)
	class = MRP_Inventory.CleanClass(class)

	return class ~= "" and MRP_Inventory.JobTools()[class] ~= nil
end

 
 
 
 
 
 
 
 
 







function MRP_Inventory.WhyKept(ply, wep)
	if not IsValid(wep) then return nil end

	local class = MRP_Inventory.CleanClass(wep:GetClass())

	if class == "" or class == "mrp_inventory" or MRP_Inventory.HardBlocked(class) then
		return { text = "Cet objet ne peut jamais être rangé.", tag = "Ne se range pas", quiet = true }
	end

	if MRP_Inventory.NoWeapons(ply) then
		return { text = "En service, vos armes ne passent pas par le sac : vous n'avez que votre dotation.", tag = "En service", service = true }
	end

	if hook.Run("MRP.WeaponLocked", ply, wep) == true then
		return { text = "Cette arme vous est liée (arme à vie, prêt de l'armurerie ou dotation d'un véhicule) : elle reste sur vous.", tag = "Liée à vous" }
	end

	if MRP_Inventory.IsJobTool(class) then
		return { text = MRP_Inventory.JobToolReason, tag = "Outil de métier" }
	end

	if MRP_Inventory.JobIssued(ply, wep) then
		return { text = "Remise par votre métier : elle reste avec lui, il vous la rend à chaque prise de poste.", tag = "Arme du métier" }
	end

	local allowed, reason = MRP_Inventory.ClassAllowed("weapon", class)

	if not allowed then
		return { text = reason or "Cette arme ne se range pas.", tag = "Ne se range pas", quiet = true }
	end

	return nil
end


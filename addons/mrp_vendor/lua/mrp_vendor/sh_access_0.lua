-- oink.industries
-- lua source: addons/mrp_vendor/lua/mrp_vendor/sh_access.lua





























MRP = MRP or {}
MRP.Vendor = MRP.Vendor or {}

local Vendor = MRP.Vendor

Vendor.MaxPlaytime = 10000    
Vendor.MaxJobs = 64

 
 
 











local function Time()
	return MRP.Time
end

 
 
 
 
 
 
function Vendor.CleanAccess(raw)
	if not istable(raw) then raw = {} end

	 
	 
	 
	local T = Time()
	local from, to = nil, nil

	if T then from, to = T.CleanRange(raw.openFrom, raw.openTo) end

	local jobs = {}

	if istable(raw.jobs) then
		for _, name in ipairs(raw.jobs) do
			if isstring(name) and name ~= "" and #jobs < Vendor.MaxJobs then
				jobs[#jobs + 1] = string.lower(string.Trim(name))
			end
		end
	end

	 
	 
	local night = T ~= nil and raw.night == true

	if night then from, to = nil, nil end

	return {
		openFrom = from,
		openTo = to,
		night = night or nil,

		 
		hideClosed = raw.hideClosed == true or nil,

		jobs = jobs,
		playtime = math.Clamp(math.floor(tonumber(raw.playtime) or 0), 0, Vendor.MaxPlaytime),
		license = raw.license == true,
	}
end

 
 
 



























 
local function switchOn()
	 
	 
	 
	 
	return not Vendor.HoursEnabled or Vendor.HoursEnabled()
end

 
 
 
function Vendor.EffectiveHours(access)
	if not switchOn() then return nil, nil end

	





	if istable(access) and access.night then
		local T = Time()

		if T and isfunction(T.Bounds) then
			local dawn, _, _, night = T.Bounds()

			return night, dawn
		end

		return nil, nil
	end

	if istable(access) and access.openFrom ~= nil and access.openTo ~= nil then
		return access.openFrom, access.openTo
	end

	return nil, nil
end

 
 
 
 
function Vendor.ShopHours(access)
	if not switchOn() then return nil, nil end

	local from, to = Vendor.EffectiveHours(access)

	if from ~= nil then return from, to end

	if not Vendor.DefaultHours then return nil, nil end

	return Vendor.DefaultHours()
end

 
function Vendor.IsNightText(text)
	local t = string.lower(string.Trim(isstring(text) and text or ""))

	return t == "nuit" or t == "la nuit"
end

 
function Vendor.HasOwnHours(access)
	return istable(access) and (access.night == true
		or (access.openFrom ~= nil and access.openTo ~= nil))
end

 
 
 
 
 
 
 
 
 
 
 
function Vendor.IsOpenAt(access, hours)
	local T = Time()
	if not T then return true end

	local from, to = Vendor.EffectiveHours(access)

	return T.IsOpenAt(from, to, hours)
end

 
function Vendor.IsOpenNow(access)
	local T = Time()
	if not T then return true end

	local from, to = Vendor.EffectiveHours(access)

	return T.IsOpenNow(from, to)
end

 
 
function Vendor.HoursLabel(access)
	local T = Time()
	if not T then return nil end

	return T.RangeLabel(Vendor.EffectiveHours(access))
end

 
 
 
 
 
 

 
function Vendor.IsShopOpenAt(access, hours)
	local T = Time()
	if not T then return true end

	local from, to = Vendor.ShopHours(access)

	return T.IsOpenAt(from, to, hours)
end

 
function Vendor.IsShopOpenNow(access)
	local T = Time()
	if not T then return true end

	local from, to = Vendor.ShopHours(access)

	return T.IsOpenNow(from, to)
end

 
function Vendor.ShopHoursLabel(access)
	local T = Time()
	if not T then return nil end

	return T.RangeLabel(Vendor.ShopHours(access))
end

 
 
 

 
local function jobOf(ply)
	local name = team.GetName(ply:Team() or 0)

	return isstring(name) and string.lower(name) or ""
end

 
local function hasLicense(ply)
	if not isfunction(ply.getDarkRPVar) then return false end

	return ply:getDarkRPVar("HasGunlicense") == true
end

 
 
 
 
 
 
function Vendor.CanAccess(ply, access)
	if not IsValid(ply) or not ply:IsPlayer() then return false, "joueur invalide" end
	if not istable(access) then return true end

	if not Vendor.IsOpenNow(access) then
		local label = Vendor.HoursLabel(access)

		return false, label and ("Fermé, ouvert de " .. label) or "Fermé"
	end

	if #access.jobs > 0 then
		local job = jobOf(ply)
		local allowed = false

		 
		 
		local def = RPExtraTeams and RPExtraTeams[ply:Team()]
		local command = def and isstring(def.command) and string.lower(def.command) or nil

		for _, name in ipairs(access.jobs) do
			if name == job or name == command then allowed = true break end
		end

		if not allowed then return false, "Pas pour votre métier" end
	end

	if access.playtime > 0 then
		local ok = MRP.Playtime and MRP.Playtime.AtLeast
			and MRP.Playtime.AtLeast(ply, access.playtime)

		 
		 
		 
		if MRP.Playtime and MRP.Playtime.AtLeast and not ok then
			return false, ("Demande %d h de jeu"):format(access.playtime)
		end
	end

	if access.license and not hasLicense(ply) then
		return false, "Licence de port d'arme exigée"
	end

	return true
end


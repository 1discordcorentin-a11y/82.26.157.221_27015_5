-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_permaweapons/sh_lock.lua



















MRP_Perma = MRP_Perma or {}

local P = MRP_Perma

 
 
 
function P.IsOrg(wep)
	return P.IsPerma(wep) and wep:GetNW2Bool("MRPPermaOrg", false) == true
end

 
function P.IsBound(wep)
	return P.IsPerma(wep) and not P.IsOrg(wep)
end

 
 
 
 
 
 
 
 
 
 
 
 
 

hook.Add("MRP.WeaponLocked", "mrp_permaweapons", function(_ply, wep)
	if not P.IsPerma(wep) then return end
	if SERVER and P.IsOrg(wep) then return end

	return true
end)

 
 
 
 
 
 
 
 
 
 
 

hook.Add("TFA_PreCanDetach", "mrp_permaweapons.Lock", function(wep)
	if P.IsPerma(wep) then return false end
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

P.Wrapped = P.Wrapped or {}

local function wrapChecker()
	local swep = weapons.GetStored("weaponchecker")
	if not swep or not isfunction(swep.GetStrippableWeapons) then return end

	local current = swep.GetStrippableWeapons
	local original = P.Wrapped[current] and P.Wrapped.checkerOriginal or current

	if not isfunction(original) then return end

	local wrapper = function(self, ent, callback)
		return original(self, ent, function(wep, ...)
			if P.IsBound(wep) then return end

			 
			local org = P.IsOrg(wep)
			local class = org and wep:GetClass()

			local r = callback(wep, ...)

			if SERVER and org and P.CheckerTook then P.CheckerTook(self, ent, wep, class) end

			return r
		end)
	end

	P.Wrapped.checkerOriginal = original
	P.Wrapped[wrapper] = true

	swep.GetStrippableWeapons = wrapper

	 
	 
	 
	for _, ent in ipairs(ents.FindByClass("weaponchecker")) do
		ent.GetStrippableWeapons = wrapper
	end
end

 
 
wrapChecker()
hook.Add("InitPostEntity", "mrp_permaweapons.Checker", wrapChecker)
hook.Add("OnReloaded", "mrp_permaweapons.Checker", wrapChecker)


-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_id/sh_config.lua








MRP_ID = MRP_ID or {}

 
MRP_ID.UNKNOWN = "Inconnu"

 
 
MRP_ID.HANDS = "mrp_combat_main"

function MRP_ID.HandsFree(ply)
	if not IsValid(ply) then return false end
	if not weapons.GetStored(MRP_ID.HANDS) then return true end  

	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == MRP_ID.HANDS then return true end

	return false, "Les mains libres pour se présenter"
end







MRP_ID.MASKED = "Individu masqué"

 
 
 
 
 
 
function MRP_ID.Blocked(ply)
	return IsValid(ply) and hook.Run("MRP_ID.Blocked", ply) == true
end

 
 
 
function MRP_ID.BlockedTarget(ply, target)
	return IsValid(ply) and IsValid(target) and hook.Run("MRP_ID.BlockTarget", ply, target) == true
end

function MRP_ID.Hidden(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("MRPIDHidden", false) or false
end

 
 
 
 
MRP_ID.TOKEN_OPEN = "\1"
MRP_ID.TOKEN_CLOSE = "\2"

 
 
 
MRP_ID.COOLDOWN = 1.5

 
MRP_ID.RANGE_MIN = 64
MRP_ID.RANGE_MAX = 512

 
MRP_ID.OFFER_MIN = 5
MRP_ID.OFFER_MAX = 120

 
MRP_ID.PLATE_MIN = 128
MRP_ID.PLATE_MAX = 2048

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_ID.Wrappers = MRP_ID.Wrappers or {}

 
 
function MRP_ID.Mark(fn)
	MRP_ID.Wrappers[fn] = true

	return fn
end

 
 
 
 
 
function MRP_ID.Keep(current, previous)
	if current == nil then return previous end

	 
	 
	 
	if MRP_ID.Wrappers[current] then return previous end

	return current
end


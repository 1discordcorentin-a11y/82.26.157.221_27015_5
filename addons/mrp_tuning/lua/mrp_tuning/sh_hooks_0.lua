-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_hooks.lua

















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.NW_LOCKPICK = "mrp_tuning.lockpick"
T.NW_ALARM = "mrp_tuning.alarm"
T.NW_EXHAUST = "mrp_tuning.exhaust"
T.NW_SOUND = "mrp_tuning.sound"
T.NW_RIM = "mrp_tuning.rim"
T.NW_BASEWHEEL = "mrp_tuning.basewheel"  
T.NW_WHEEL = "mrp_tuning.wheel"    
T.NW_SKIN = "mrp_tuning.skin"      
T.NW_KIT_KEPT = "mrp_tuning.kitkept"  
T.NW_GRADIENT = "mrp_tuning.grad"    
T.NW_FINISH = "mrp_tuning.finish"    

hook.Add("lockpickTime", "mrp_tuning.Lock", function(ply, ent)
	if not IsValid(ent) or not IsValid(ply) then return end

	local extra = ent:GetNW2Float(T.NW_LOCKPICK, 0)
	if extra <= 0 then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or not isfunction(wep.GetTotalLockpicks) then return end

	 
	 
	local base = util.SharedRandom("DarkRP_Lockpick" .. wep:EntIndex() .. "_"
		.. wep:GetTotalLockpicks(), 10, 30)

	return base * (1 + extra)
end)


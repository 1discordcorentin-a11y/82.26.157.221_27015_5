-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/sh_duty.lua








local A = MRP_Admin

function A.IsOnDuty(ply)
	return IsValid(ply) and ply:GetNW2Bool("mrp_admin_duty", false)
end

 
A.CLOAK_MAT = "models/effects/vol_light001"











function A.IsCloaked(ply)
	if A.IsOnDuty(ply) and ply:GetNW2Bool("mrp_admin_cloak", false) then return true end

	return CLIENT and IsValid(ply) and not ply.MRP_AdminSeeThrough and ply:GetMaterial() == A.CLOAK_MAT
end

 
 
 
function A.SeesCloaked(viewer)
	return A.IsOnDuty(viewer)
end

 
function A.IsStaff(ply)
	return A.InGroups ~= nil and A.InGroups(ply, "duty_groups")
end

 
hook.Add("PlayerFootstep", "MRP_Admin.Cloak", function(ply)
	if A.IsCloaked(ply) and A.Setting("silent") then return true end
end)

















A.NOCLIP_MIN = 0.2
A.NOCLIP_CVAR = "mrp_admin_noclip_vitesse"

 
function A.NoclipMax()
	local v = isfunction(A.Setting) and tonumber(A.Setting("noclip_max")) or nil

	if not v or v ~= v then return 5 end

	return math.Clamp(v, 1, 10)
end

 
function A.ClampNoclip(v)
	v = tonumber(v)

	if not v or v ~= v then return 1 end

	return math.Round(math.Clamp(v, A.NOCLIP_MIN, A.NoclipMax()), 1)
end

 
function A.NoclipFactor(ply)
	if not IsValid(ply) or not A.IsOnDuty(ply) then return 1 end

	local raw

	if SERVER then
		raw = ply:GetInfo(A.NOCLIP_CVAR)
	else
		if ply ~= LocalPlayer() then return 1 end

		local cv = GetConVar(A.NOCLIP_CVAR)

		raw = cv and cv:GetString()
	end

	 
	 
	local v = tonumber(raw)

	if not v or v <= 0 then return 1 end

	return A.ClampNoclip(v)
end

 
local monitor = A.Mod and A.Mod.HookMonitor or function(event, id, fn) hook.Add(event, id, fn) end

monitor("SetupMove", "MRP_Admin.NoclipSpeed", function(ply, mv)
	local f = ply:GetMoveType() == MOVETYPE_NOCLIP and A.NoclipFactor(ply) or 1

	if f ~= 1 then
		ply.MRP_NoclipFrom = mv:GetOrigin()
		ply.MRP_NoclipFactor = f
	else
		ply.MRP_NoclipFrom = nil
	end
end)

monitor("FinishMove", "MRP_Admin.NoclipSpeed", function(ply, mv)
	local from = ply.MRP_NoclipFrom

	if not from then return end

	ply.MRP_NoclipFrom = nil

	if ply:GetMoveType() ~= MOVETYPE_NOCLIP then return end

	mv:SetOrigin(from + (mv:GetOrigin() - from) * (ply.MRP_NoclipFactor or 1))
end)

 
 
 
 
hook.Add("MRP.UltraAccess", "mrp_admin", function(ply)
	if A.InGroups and A.InGroups(ply, "ultra_groups") then return true end
end)



















A.PRIV_PHYSGUN_PROPS = "mrp_admin_physgun_props"

if MRP and MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(A.PRIV_PHYSGUN_PROPS, "admin",
		"Prendre au physgun les props et objets des autres joueurs (en poste, selon mrp_config)")
end

 
function A.CanPhysgunOwned(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if not MRP.HasAccess(ply, A.PRIV_PHYSGUN_PROPS) then return false end

	local needsDuty = not isfunction(A.Setting) or A.Setting("physgun_props_duty") ~= false

	if needsDuty and not A.IsOnDuty(ply) and not (A.InGroups and A.InGroups(ply, "exempt_groups")) then
		return false
	end

	return true
end

A.GProtectWrappers = A.GProtectWrappers or {}

 
function A.WrapGProtect()
	if not istable(gProtect) or not isfunction(gProtect.HandlePermissions) then return end

	local cur = gProtect.HandlePermissions

	if A.GProtectWrappers[cur] then return end

	A.GProtectBase = cur

	local function wrapped(ply, ent, permission, ...)
		if permission == "weapon_physgun" and IsValid(ent) and not ent:IsPlayer()
			and isstring(ent.gPOwner) and ent.gPOwner ~= "" and A.CanPhysgunOwned(ply) then
			return true
		end

		return A.GProtectBase(ply, ent, permission, ...)
	end

	A.GProtectWrappers[wrapped] = true
	gProtect.HandlePermissions = wrapped
end

A.WrapGProtect()

 
 
hook.Add("InitPostEntity", "MRP_Admin.GProtect", function() A.WrapGProtect() end)


-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_perms.lua























 
 
if SERVER then AddCSLuaFile("mrp_core/sh_mod.lua") end
include("mrp_core/sh_mod.lua")
if SERVER then include("mrp_core/sv_mod.lua") end

MRP.Priv = MRP.Priv or {}

 
MRP.PrivInfo = MRP.PrivInfo or {}

local FALLBACK = {
	user       = function(ply) return true end,
	admin      = function(ply) return ply:IsAdmin() end,
	superadmin = function(ply) return ply:IsSuperAdmin() end,
}

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP.PushPrivileges()
	if not SERVER or not MRP.Mod or not MRP.Mod.Ready() then return 0 end

	local pushed = 0

	for name, minAccess in pairs(MRP.Priv) do
		if MRP.Mod.Register(name, minAccess, MRP.PrivInfo[name]) then
			pushed = pushed + 1
		end
	end

	return pushed
end

 
 
 
 
 
 
function MRP.RegisterPrivilege(name, minAccess, description)
	minAccess = FALLBACK[minAccess] and minAccess or "superadmin"

	MRP.Priv[name] = minAccess
	MRP.PrivInfo[name] = description

	 
	 
	if SERVER and MRP.Mod and MRP.Mod.Ready() then
		MRP.Mod.Register(name, minAccess, description)
	end

	return name
end

 
 
hook.Add("InitPostEntity", "MRP.Perms.Push", function()
	local pushed = MRP.PushPrivileges()

	if SERVER and pushed > 0 then
		print(("[mrp_core] %d privilege(s) declare(s) aupres de %s"):format(pushed, MRP.Mod.Name))
	end
end)

 
MRP.PushPrivileges()

 
 
 
 
 
 
 
 
 
 
 
function MRP.HasAccess(ply, name, target)
	if not IsValid(ply) then return false end
	if not ply:IsPlayer() then return false end

	local allowed = MRP.Mod and MRP.Mod.Query(ply, name)

	if allowed ~= nil then return allowed end

	local check = FALLBACK[MRP.Priv[name] or "superadmin"]

	return check(ply)
end

 
 
 
function MRP.RequireAccess(ply, name, silent)
	if MRP.HasAccess(ply, name) then return true end

	if SERVER and not silent then
		MRP.NotifyPlayer(ply, "Accès refusé.", "danger")
	end

	 
	 
	 
	if SERVER and IsValid(ply) and ply:IsPlayer() then
		local info = debug.getinfo(2, "S")
		hook.Run("MRP.AccesRefuse", ply, name, info and info.short_src)
	end

	return false
end


-- oink.industries
-- lua source: addons/mrp_entretien/lua/autorun/mrp_entretien.lua
AddCSLuaFile()






























MRP_Entretien = MRP_Entretien or {}
MRP_Entretien.Version = "1.0.0"

local SHARED = { "sh_settings.lua", "sh_geometry.lua", "sh_style.lua" }
local SERVER_FILES = { "sv_entretien.lua", "sv_bulle.lua" }
local CLIENT_FILES = { "cl_entretien.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_entretien/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_entretien/" .. f) end
end

local function boot()
	if MRP_Entretien.Booted and not MRP_Entretien.Reloading then return end

	if not istable(MRP) or not MRP.Net or not MRP.Settings then
		MsgN("[mrp_entretien] mrp_core absent : rien n'est chargé")
		return
	end

	 
	 
	local function inc(f)
		if not file.Exists("mrp_entretien/" .. f, "LUA") then return end
		include("mrp_entretien/" .. f)
	end

	 
	for _, f in ipairs(SHARED) do
		if f == "sh_settings.lua" or (AptInst and AptInst.RegisterProcedural) then inc(f) end
	end

	for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do inc(f) end

	MRP_Entretien.Booted = true
	print(("[mrp_entretien] v%s chargé%s"):format(MRP_Entretien.Version,
		(AptInst and AptInst.RegisterProcedural) and "" or " (sans vip_appartements : pas de salle hors carte)"))
end

 
 
if istable(MRP) and MRP.Net and MRP.Settings and ((AptInst and AptInst.RegisterProcedural) or MRP_Entretien.Booted) then
	MRP_Entretien.Reloading = true
	boot()
	MRP_Entretien.Reloading = nil
else
	 
	hook.Add("Initialize", "mrp_entretien.Boot", function() timer.Simple(0, boot) end)
end


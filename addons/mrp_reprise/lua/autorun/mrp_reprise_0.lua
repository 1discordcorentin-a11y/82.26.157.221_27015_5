-- oink.industries
-- lua source: addons/mrp_reprise/lua/autorun/mrp_reprise.lua
AddCSLuaFile()



























MRP_Reprise = MRP_Reprise or {}
MRP_Reprise.Version = "1.2.0"

local SHARED_FILES = { "sh_settings.lua" }
local SERVER_FILES = { "sv_base.lua", "sv_familles.lua", "sv_tiers.lua", "sv_suivi.lua", "sv_reprise.lua", "sv_staff.lua" }
local CLIENT_FILES = { "cl_reprise.lua" }

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_reprise/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_reprise/" .. f) end
end

local function boot()
	 
	if not MRP or not MRP.Settings or (SERVER and not MRP.DB) then
		MsgC(Color(255, 90, 90), "[mrp_reprise] mrp_core introuvable : reprise non chargée.\n")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_reprise/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_reprise/" .. f) end
		print(("[mrp_reprise] reprise après crash v%s chargée"):format(MRP_Reprise.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_reprise/" .. f) end
	end
end

 
 
 
if MRP and MRP.Settings then boot() else hook.Add("Initialize", "MRP_Reprise.Boot", function() boot() end) end


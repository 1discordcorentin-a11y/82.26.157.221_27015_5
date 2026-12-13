-- oink.industries
-- lua source: addons/mrp_identite/lua/autorun/mrp_identite.lua
AddCSLuaFile()

























MRP_Identite = MRP_Identite or {}
MRP_Identite.Version = "1.0.0"

local SHARED_FILES = { "sh_config.lua" }
local SERVER_FILES = { "sv_identite.lua" }
local CLIENT_FILES = { "cl_carte.lua" }

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_identite/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_identite/" .. f) end
end

local function boot()
	if not MRP or not MRP.Net then
		MsgC(Color(255, 90, 90), "[mrp_identite] mrp_core introuvable : carte non chargée.\n")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_identite/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_identite/" .. f) end
		print(("[mrp_identite] carte d'identité v%s chargée"):format(MRP_Identite.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_identite/" .. f) end
	end
end

 
 
if MRP and MRP.Net then boot() else hook.Add("Initialize", "MRP_Identite.Boot", boot) end

